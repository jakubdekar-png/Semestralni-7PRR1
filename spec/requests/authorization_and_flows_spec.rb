require "rails_helper"

RSpec.describe "Authorization, CRUD, Ransack, Pagination and Dashboard", type: :request do
  before(:all) do
    Rails.application.load_seed
  end

  after(:all) do
    TermRegistration.delete_all
    ExamTerm.delete_all
    StudentSubject.delete_all
    TeacherSubject.delete_all
    Subject.delete_all
    Room.delete_all
    Grade.delete_all
    Teacher.delete_all
    Student.delete_all
    User.delete_all
  end

  let(:admin_user) { User.find_by!(email: "admin@osu.cz") }
  let(:teacher_user) { User.find_by!(email: "pedagog1@osu.cz") }
  let(:other_teacher_user) { User.find_by!(email: "pedagog2@osu.cz") }
  let(:student_user) { User.find_by!(email: "student1@osu.cz") }

  describe "Unauthenticated access" do
    it "redirects guests to login page" do
      get root_path
      expect(response).to redirect_to(new_user_session_path)

      get exam_terms_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "Teacher workflows and permissions" do
    before { sign_in teacher_user }

    it "renders dashboard, my subjects, and my terms with Ransack filtering & sorting" do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Přehled portálu")

      get subjects_path, params: { q: { code_cont: "ROR", s: "name asc" } }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Ruby on Rails")

      get exam_terms_path, params: { q: { teacher_last_name_cont: "Novák", s: "starts_at desc" } }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("ROR")
    end

    it "creates a future exam term and rejects a past exam term with validation error" do
      subject_ror = Subject.find_by!(code: "ROR")
      room_a201 = Room.find_by!(code: "A201")

      post exam_terms_path, params: {
        exam_term: {
          subject_id: subject_ror.id,
          room_id: room_a201.id,
          starts_at: 2.days.ago.strftime("%Y-%m-%dT%H:%M"),
          max_students: 10,
          note: "Chybný minulý termín"
        }
      }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("budoucnosti")

      expect {
        post exam_terms_path, params: {
          exam_term: {
            subject_id: subject_ror.id,
            room_id: room_a201.id,
            starts_at: 20.days.from_now.strftime("%Y-%m-%dT%H:%M"),
            max_students: 10,
            note: "Nový platný termín",
            instructions: "<p>Pokyny</p>"
          }
        }
      }.to change(ExamTerm, :count).by(1)
      expect(response).to redirect_to(exam_term_path(ExamTerm.last))
    end

    it "prevents teacher from accessing admin-only actions with friendly Czech alert (no error page)" do
      get new_subject_path
      expect(response).to redirect_to(root_path)
      follow_redirect!
      expect(response.body).to include("Nemáte oprávnění")
    end

    it "allows teacher to grade students on a past term via nested attributes and send reminder emails" do
      past_term = teacher_user.teacher.exam_terms.past.first
      reg = past_term.term_registrations.first
      grade_zp = Grade.find_by!(label: "Započteno", grade_type: "Zp")

      patch grade_exam_term_path(past_term), params: {
        exam_term: {
          term_registrations_attributes: {
            "0" => { id: reg.id, grade_id: grade_zp.id, note: "Ověřeno v testu" }
          }
        }
      }
      expect(response).to redirect_to(exam_term_path(past_term))
      expect(reg.reload.note).to eq("Ověřeno v testu")

      expect {
        post send_reminder_exam_term_path(past_term)
      }.to have_enqueued_mail(RegistrationMailer, :term_reminder).exactly(past_term.term_registrations.count).times
    end
  end

  describe "Student workflows and permissions" do
    before { sign_in student_user }

    it "renders dashboard, my subjects, listed terms, and my registrations" do
      get root_path
      expect(response).to have_http_status(:ok)

      get subjects_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Moje předměty")

      get exam_terms_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Vypsané termíny")

      get term_registrations_path
      expect(response).to have_http_status(:ok)
    end

    it "prevents student from creating exam terms with friendly AccessDenied message" do
      get new_exam_term_path
      expect(response).to redirect_to(root_path)
      follow_redirect!
      expect(response.body).to include("Nemáte oprávnění")
    end

    it "allows student to register and unregister on an available future term and blocks full terms" do
      ror_term = ExamTerm.upcoming.joins(:subject).find_by!(subjects: { code: "ROR" })
      expect {
        post exam_term_term_registrations_path(ror_term)
      }.to change(TermRegistration, :count).by(1)
       .and have_enqueued_mail(RegistrationMailer, :registered)

      reg = TermRegistration.find_by!(exam_term: ror_term, student: student_user.student)

      expect {
        delete term_registration_path(reg)
      }.to change(TermRegistration, :count).by(-1)

      # Full term DB1 (max_students: 2, already 2 students registered)
      full_term = ExamTerm.upcoming.find_by!(note: "Předtermín DB1 (omezená kapacita)")
      expect {
        post exam_term_term_registrations_path(full_term)
      }.not_to change(TermRegistration, :count)
    end
  end

  describe "Admin workflows and pagination" do
    before { sign_in admin_user }

    it "supports pagination on ExamTerms and Subjects and CRUD on Rooms" do
      get exam_terms_path, params: { page: 2 }
      expect(response).to have_http_status(:ok)

      get subjects_path, params: { page: 2 }
      expect(response).to have_http_status(:ok)

      expect {
        post rooms_path, params: { room: { code: "D404", description: "Nová učebna", capacity: 32, building: "D" } }
      }.to change(Room, :count).by(1)

      room = Room.find_by!(code: "D404")
      expect {
        delete room_path(room)
      }.to change(Room, :count).by(-1)
    end
  end
end
