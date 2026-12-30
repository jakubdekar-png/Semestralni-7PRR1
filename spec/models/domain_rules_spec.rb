require "rails_helper"

RSpec.describe "Modely, asociace, validace, callbacky a scopy", type: :model do
  let(:room) { Room.create!(code: "a105", description: "Testovací učebna", capacity: 10, building: "A") }
  let(:teacher_user) { User.create!(email: "t1@osu.cz", password: "password123", role: :teacher) }
  let(:teacher) { Teacher.create!(user: teacher_user, teacher_code: "p101", first_name: "Jan", last_name: "Novák") }
  let(:student_user) { User.create!(email: "s1@osu.cz", password: "password123", role: :student) }
  let(:student) do
    Student.create!(
      user: student_user,
      student_code: "s101",
      first_name: "Lukáš",
      last_name: "Král",
      study_year: 2,
      gdpr_consent: true
    )
  end
  let(:subject_rec) do
    Subject.create!(
      code: "tst1",
      name: "Testovací předmět",
      credits: 5,
      lecture_hours: 2,
      seminar_hours: 2,
      completion_type: "Zk",
      annotation: "Podrobná anotace testovacího předmětu pro RSpec."
    )
  end

  before do
    TeacherSubject.create!(teacher: teacher, subject: subject_rec)
    StudentSubject.create!(student: student, subject: subject_rec)
  end

  it "normalizuje kódy pomocí callbacků before_validation" do
    expect(room.code).to eq("A105")
    expect(teacher.teacher_code).to eq("P101")
    expect(student.student_code).to eq("S101")
    expect(subject_rec.code).to eq("TST1")
  end

  it "ověřuje formát kódu místnosti s vlastní přeloženou chybovou hláškou" do
    invalid_room = Room.new(code: "bad!", description: "Učebna", capacity: 10)
    expect(invalid_room).not_to be_valid
    expect(invalid_room.errors[:code].first).to include("1–2 velká písmena")
  end

  it "vyžaduje souhlas se zpracováním údajů (acceptance) při vytvoření studenta" do
    u = User.create!(email: "s2@osu.cz", password: "password123", role: :student)
    s = Student.new(user: u, student_code: "S102", first_name: "Eva", last_name: "Nová", study_year: 1, gdpr_consent: false)
    expect(s).not_to be_valid
    expect(s.errors[:gdpr_consent]).not_to be_empty
  end

  it "odmítne vypsání termínu v minulosti" do
    term = ExamTerm.new(
      subject: subject_rec,
      teacher: teacher,
      room: room,
      starts_at: 2.hours.ago,
      max_students: 5
    )
    expect(term).not_to be_valid
    expect(term.errors[:starts_at].first).to include("budoucnosti")
  end

  it "odmítne termín s uzávěrkou přihlašování po datu konání (validace comparison)" do
    start_time = 5.days.from_now
    term = ExamTerm.new(
      subject: subject_rec,
      teacher: teacher,
      room: room,
      starts_at: start_time,
      registration_deadline: start_time + 1.hour,
      max_students: 5
    )
    expect(term).not_to be_valid
    expect(term.errors[:registration_deadline]).not_to be_empty
  end

  it "odmítne termín, pokud max_students překračuje kapacitu místnosti" do
    term = ExamTerm.new(
      subject: subject_rec,
      teacher: teacher,
      room: room,
      starts_at: 5.days.from_now,
      max_students: 50
    )
    expect(term).not_to be_valid
    expect(term.errors[:max_students].first).to include("kapacitu")
  end

  it "odmítne termín, pokud pedagog zvolený předmět nevyučuje" do
    other_subject = Subject.create!(
      code: "OTH1",
      name: "Cizí předmět",
      credits: 4,
      lecture_hours: 2,
      seminar_hours: 2,
      completion_type: "Zp",
      annotation: "Předmět vyučovaný jiným pedagogem."
    )
    term = ExamTerm.new(
      subject: other_subject,
      teacher: teacher,
      room: room,
      starts_at: 5.days.from_now,
      max_students: 5
    )
    expect(term).not_to be_valid
    expect(term.errors[:subject]).not_to be_empty
  end

  it "nastaví výchozí uzávěrku přihlašování callbackem a podporuje ActionText a Active Storage" do
    term = ExamTerm.create!(
      subject: subject_rec,
      teacher: teacher,
      room: room,
      starts_at: 5.days.from_now,
      max_students: 5,
      instructions: "<p>Důležité pokyny ke zkoušce</p>"
    )
    expect(term.registration_deadline).to be_within(1.second).of(term.starts_at - 24.hours)
    expect(term.instructions.to_plain_text).to include("Důležité pokyny")

    term.materials.attach(io: StringIO.new("test"), filename: "zadani.txt", content_type: "text/plain")
    expect(term.materials).to be_attached
  end

  describe "Pravidla zápisu studenta na termín (TermRegistration)" do
    let(:term1) do
      ExamTerm.create!(subject: subject_rec, teacher: teacher, room: room, starts_at: 5.days.from_now, max_students: 1)
    end
    let(:term2) do
      ExamTerm.create!(subject: subject_rec, teacher: teacher, room: room, starts_at: 8.days.from_now, max_students: 5)
    end

    it "brání duplicitnímu zápisu, zápisu na více platných termínů téhož předmětu i překročení kapacity" do
      reg = TermRegistration.create!(exam_term: term1, student: student)
      expect(reg.registered_at).to be_present

      # 1. Duplicitní zápis na stejný termín
      dup = TermRegistration.new(exam_term: term1, student: student)
      expect(dup).not_to be_valid
      expect(dup.errors[:student_id]).not_to be_empty

      # 2. Zápis na druhý platný budoucí termín stejného předmětu
      second_term_reg = TermRegistration.new(exam_term: term2, student: student)
      expect(second_term_reg).not_to be_valid
      expect(second_term_reg.errors[:base].join).to include("jiný platný budoucí termín")

      # 3. Překročení maximální kapacity termínu (max_students = 1)
      u2 = User.create!(email: "s2@osu.cz", password: "password123", role: :student)
      student2 = Student.create!(user: u2, student_code: "S102", first_name: "Tereza", last_name: "Malá", study_year: 2, gdpr_consent: true)
      StudentSubject.create!(student: student2, subject: subject_rec)

      over_cap = TermRegistration.new(exam_term: term1, student: student2)
      expect(over_cap).not_to be_valid
      expect(over_cap.errors[:base].join).to include("plně obsazen")
    end

    it "zařadí e-maily RegistrationMailer.registered a RegistrationMailer.graded přes deliver_later" do
      grade_zk = Grade.create!(label: "Výborně", grade_type: "Zk", passing: true, sort_order: 1)

      expect {
        TermRegistration.create!(exam_term: term2, student: student)
      }.to have_enqueued_mail(RegistrationMailer, :registered)

      reg = TermRegistration.last
      expect {
        term2.update!(term_registrations_attributes: [ { id: reg.id, grade_id: grade_zk.id, note: "Skvělá práce" } ])
      }.to have_enqueued_mail(RegistrationMailer, :graded)

      expect(reg.reload.grade).to eq(grade_zk)
    end
  end
end
