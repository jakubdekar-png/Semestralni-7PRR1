# frozen_string_literal: true

puts "Seeding OSU Termíny database..."

# 1. Grades (číselník výsledků)
grades_data = [
  { label: "Výborně",      grade_type: "Zk", passing: true,  sort_order: 1 },
  { label: "Velmi dobře",  grade_type: "Zk", passing: true,  sort_order: 2 },
  { label: "Dobře",        grade_type: "Zk", passing: true,  sort_order: 3 },
  { label: "Nevyhověl",    grade_type: "Zk", passing: false, sort_order: 4 },
  { label: "Započteno",    grade_type: "Zp", passing: true,  sort_order: 1 },
  { label: "Nezapočteno",  grade_type: "Zp", passing: false, sort_order: 2 }
]

grades = {}
grades_data.each do |attrs|
  grade = Grade.find_or_initialize_by(label: attrs[:label], grade_type: attrs[:grade_type])
  grade.update!(attrs)
  grades["#{attrs[:grade_type]}:#{attrs[:label]}"] = grade
end

# 2. Rooms (číselník místností)
rooms_data = [
  { code: "A101", description: "Velká posluchárna",    capacity: 120, building: "Budova A" },
  { code: "A201", description: "Počítačová učebna 1",  capacity: 28,  building: "Budova A" },
  { code: "B104", description: "Seminární místnost",   capacity: 35,  building: "Budova B" },
  { code: "B205", description: "Počítačová učebna 2",  capacity: 24,  building: "Budova B" },
  { code: "C301", description: "Laboratoř sítí",       capacity: 18,  building: "Budova C" },
  { code: "L012", description: "Konzultační místnost", capacity: 6,   building: "Budova C" }
]

rooms = {}
rooms_data.each do |attrs|
  room = Room.find_or_initialize_by(code: attrs[:code])
  room.update!(attrs)
  rooms[room.code] = room
end

# 3. Admin user
admin_user = User.find_or_initialize_by(email: "admin@osu.cz")
admin_user.password = "heslo123"
admin_user.password_confirmation = "heslo123"
admin_user.role = :admin
admin_user.save!

# 4. Teachers (min. 5 pedagogů)
teachers_data = [
  { email: "pedagog1@osu.cz", code: "P001", first_name: "Jan",    last_name: "Novák",     title_before: "doc. Ing.",  title_after: "Ph.D.", dept: "Katedra informatiky" },
  { email: "pedagog2@osu.cz", code: "P002", first_name: "Petra",  last_name: "Svobodová", title_before: "Mgr.",       title_after: "Ph.D.", dept: "Katedra informatiky" },
  { email: "pedagog3@osu.cz", code: "P003", first_name: "Martin", last_name: "Dvořák",    title_before: "Ing.",       title_after: "",      dept: "Katedra aplikované matematiky" },
  { email: "pedagog4@osu.cz", code: "P004", first_name: "Eva",    last_name: "Černá",     title_before: "RNDr.",      title_after: "Ph.D.", dept: "Katedra informatiky" },
  { email: "pedagog5@osu.cz", code: "P005", first_name: "Tomáš",  last_name: "Procházka", title_before: "prof. RNDr.", title_after: "CSc.", dept: "Katedra počítačových věd" }
]

teachers = {}
teachers_data.each do |t|
  user = User.find_or_initialize_by(email: t[:email])
  user.password = "heslo123"
  user.password_confirmation = "heslo123"
  user.role = :teacher
  user.save!

  teacher = Teacher.find_or_initialize_by(user: user)
  teacher.update!(
    teacher_code: t[:code],
    first_name: t[:first_name],
    last_name: t[:last_name],
    title_before: t[:title_before],
    title_after: t[:title_after],
    department: t[:dept]
  )
  teachers[t[:code]] = teacher
end

# 5. Students (min. 5 studentů – zde 6)
students_data = [
  { email: "student1@osu.cz", code: "S001", first_name: "Lukáš",    last_name: "Král",     program: "Aplikovaná informatika", year: 2 },
  { email: "student2@osu.cz", code: "S002", first_name: "Tereza",   last_name: "Malá",     program: "Aplikovaná informatika", year: 2 },
  { email: "student3@osu.cz", code: "S003", first_name: "Jakub",    last_name: "Veselý",   program: "Softwarové inženýrství", year: 3 },
  { email: "student4@osu.cz", code: "S004", first_name: "Karolína", last_name: "Horáková", program: "Softwarové inženýrství", year: 1 },
  { email: "student5@osu.cz", code: "S005", first_name: "Ondřej",   last_name: "Beneš",    program: "Aplikovaná informatika", year: 3 },
  { email: "student6@osu.cz", code: "S006", first_name: "Klára",    last_name: "Fialová",  program: "Datová analytika",       year: 2 }
]

students = {}
students_data.each do |s|
  user = User.find_or_initialize_by(email: s[:email])
  user.password = "heslo123"
  user.password_confirmation = "heslo123"
  user.role = :student
  user.save!

  student = Student.find_or_initialize_by(user: user)
  student.update!(
    student_code: s[:code],
    first_name: s[:first_name],
    last_name: s[:last_name],
    study_program: s[:program],
    study_year: s[:year],
    gdpr_consent: true
  )
  students[s[:code]] = student
end

# 6. Subjects (číselník předmětů)
subjects_data = [
  { code: "ROR", name: "Ruby on Rails",                    credits: 6, lecture_hours: 2, seminar_hours: 2, completion_type: "Zp,Zk", annotation: "Vývoj moderních webových aplikací v jazyce Ruby a frameworku Ruby on Rails s důrazem na MVC, ActiveRecord a testování." },
  { code: "DB1", name: "Databázové systémy 1",             credits: 5, lecture_hours: 2, seminar_hours: 2, completion_type: "Zp,Zk", annotation: "Relační datový model, normální formy, jazyk SQL, transakce a optimalizace dotazů." },
  { code: "ALG", name: "Algoritmy a datové struktury",     credits: 6, lecture_hours: 2, seminar_hours: 2, completion_type: "Zk",    annotation: "Asymptotická složitost, třídicí algoritmy, stromy, grafy a dynamické programování." },
  { code: "WEB", name: "Webové technologie",               credits: 4, lecture_hours: 1, seminar_hours: 2, completion_type: "Zp",    annotation: "HTML5, CSS3, Tailwind CSS, přístupnost a moderní klientský JavaScript." },
  { code: "OPS", name: "Operační systémy",                 credits: 5, lecture_hours: 2, seminar_hours: 2, completion_type: "Zk",    annotation: "Správa procesů, vláken, paměti, souborových systémů a základy administrace Linuxu." },
  { code: "SWI", name: "Softwarové inženýrství",           credits: 5, lecture_hours: 2, seminar_hours: 2, completion_type: "Zp,Zk", annotation: "Životní cyklus softwaru, agilní metodiky, návrhové vzory, CI/CD a zajištění kvality." },
  { code: "MAT", name: "Diskrétní matematika",             credits: 5, lecture_hours: 2, seminar_hours: 2, completion_type: "Zk",    annotation: "Výroková a predikátová logika, teorie množin, kombinatorika a základy teorie grafů." },
  { code: "NET", name: "Počítačové sítě",                  credits: 5, lecture_hours: 2, seminar_hours: 2, completion_type: "Zp,Zk", annotation: "Síťové architektury ISO/OSI a TCP/IP, směrování, přepínání a síťová bezpečnost." },
  { code: "SEC", name: "Bezpečnost informačních systémů",  credits: 4, lecture_hours: 2, seminar_hours: 1, completion_type: "Zp",    annotation: "Kryptografie, autentizace, autorizace, OWASP Top 10 a obrana webových aplikací." }
]

subjects = {}
subjects_data.each do |attrs|
  subject = Subject.find_or_initialize_by(code: attrs[:code])
  subject.update!(attrs)
  subjects[subject.code] = subject
end

# Attach sample syllabus files via Active Storage
%w[ROR DB1].each do |code|
  subject = subjects[code]
  next if subject.syllabus.attached?

  subject.syllabus.attach(
    io: StringIO.new("Sylabus předmětu #{subject.code} – #{subject.name}\n\n#{subject.annotation}\n\nPožadavky k ukončení: #{subject.completion_type}\nKredity: #{subject.credits}\n"),
    filename: "sylabus_#{code.downcase}.txt",
    content_type: "text/plain"
  )
end

# 7. Teacher <-> Subject (M:N)
teacher_subject_map = {
  "P001" => %w[ROR SWI WEB],
  "P002" => %w[DB1 SEC ROR],
  "P003" => %w[MAT ALG],
  "P004" => %w[OPS NET],
  "P005" => %w[ALG SWI SEC]
}

teacher_subject_map.each do |t_code, s_codes|
  s_codes.each do |s_code|
    TeacherSubject.find_or_create_by!(teacher: teachers[t_code], subject: subjects[s_code])
  end
end

# 8. Student <-> Subject (M:N)
student_subject_map = {
  "S001" => %w[ROR DB1 ALG WEB SWI],
  "S002" => %w[ROR DB1 WEB MAT SEC],
  "S003" => %w[ROR SWI OPS NET SEC],
  "S004" => %w[DB1 ALG MAT WEB],
  "S005" => %w[ROR ALG OPS NET SWI],
  "S006" => %w[DB1 MAT SEC WEB]
}

student_subject_map.each do |st_code, s_codes|
  s_codes.each do |s_code|
    StudentSubject.find_or_create_by!(student: students[st_code], subject: subjects[s_code])
  end
end

# 9. ExamTerms (14 terms: 10 future + 4 past so pagination & grading both work immediately)
base_future = 5.days.from_now.change(hour: 9, min: 0, sec: 0)
base_past   = 10.days.ago.change(hour: 10, min: 0, sec: 0)

terms_spec = [
  # Upcoming terms
  { key: :ror_1, subject: "ROR", teacher: "P001", room: "A201", starts_at: base_future,                max: 15, note: "1. řádný termín zkoušky z RoR", instructions: "<p>Přineste si prosím <strong>ISIC kartu</strong>. Součástí zkoušky je praktická úloha v Rails a ústní obhajoba projektu.</p>" },
  { key: :ror_2, subject: "ROR", teacher: "P001", room: "B205", starts_at: base_future + 7.days,       max: 12, note: "2. řádný termín zkoušky z RoR", instructions: "<p>Druhý řádný termín. K dispozici budou školní počítače s připraveným prostředím.</p>" },
  { key: :db1_1, subject: "DB1", teacher: "P002", room: "L012", starts_at: base_future + 2.days,       max: 2,  note: "Předtermín DB1 (omezená kapacita)", instructions: "<p>Ústní předtermín v konzultační místnosti – pouze pro 2 studenty.</p>" },
  { key: :db1_2, subject: "DB1", teacher: "P002", room: "A101", starts_at: base_future + 9.days,       max: 40, note: "Hlavní písemný termín DB1", instructions: "<p>Písemný test z návrhu ERD, normalizace a SQL dotazů (90 minut).</p>" },
  { key: :alg_1, subject: "ALG", teacher: "P003", room: "B104", starts_at: base_future + 3.days,       max: 25, note: "1. termín – písemná + ústní část", instructions: "<p>Zaměření na grafové algoritmy a analýzu složitosti.</p>" },
  { key: :web_1, subject: "WEB", teacher: "P001", room: "A201", starts_at: base_future + 4.days,       max: 20, note: "Obhajoba zápočtových webů", instructions: "<p>Prezentace funkční responzivní webové stránky (cca 10 min na studenta).</p>" },
  { key: :ops_1, subject: "OPS", teacher: "P004", room: "C301", starts_at: base_future + 6.days,       max: 15, note: "Praktická zkouška v Linuxu", instructions: "<p>Práce v terminálu, skriptování v Bashi a správa procesů.</p>" },
  { key: :swi_1, subject: "SWI", teacher: "P005", room: "B104", starts_at: base_future + 8.days,       max: 30, note: "Řádný termín SWI", instructions: "<p>UML diagramy, návrhové vzory a řízení softwarového projektu.</p>" },
  { key: :mat_1, subject: "MAT", teacher: "P003", room: "A101", starts_at: base_future + 11.days,      max: 50, note: "Písemná zkouška z diskrétní matematiky", instructions: "<p>Povoleny jsou pouze psací potřeby, bez kalkulačky.</p>" },
  { key: :net_1, subject: "NET", teacher: "P004", room: "C301", starts_at: base_future + 12.days,      max: 16, note: "Konfigurace směrovačů a test", instructions: "<p>Praktické zapojení podsítí a teoretický test z TCP/IP.</p>" },

  # Past terms (for grading & dashboard statistics)
  { key: :ror_past, subject: "ROR", teacher: "P001", room: "A201", starts_at: base_past,              max: 15, note: "Předtermín zápočtu z RoR", past: true, instructions: "<p>Kontrola splnění průběžných cvičení a miniaplikace.</p>" },
  { key: :db1_past, subject: "DB1", teacher: "P002", room: "B205", starts_at: base_past - 2.days,     max: 20, note: "Zápočtový test SQL", past: true, instructions: "<p>Praktické psaní SQL dotazů nad zkušební databází.</p>" },
  { key: :alg_past, subject: "ALG", teacher: "P003", room: "B104", starts_at: base_past - 4.days,     max: 25, note: "Předtermín zkoušky ALG", past: true, instructions: "<p>Písemná práce na datové struktury.</p>" },
  { key: :sec_past, subject: "SEC", teacher: "P005", room: "C301", starts_at: base_past - 6.days,     max: 18, note: "Zápočtový projekt SEC", past: true, instructions: "<p>Bezpečnostní audit ukázkové aplikace.</p>" }
]

exam_terms = {}
terms_spec.each do |spec|
  term = ExamTerm.find_or_initialize_by(
    subject: subjects[spec[:subject]],
    teacher: teachers[spec[:teacher]],
    note: spec[:note]
  )
  term.room = rooms[spec[:room]]
  term.starts_at = spec[:starts_at]
  term.registration_deadline = spec[:starts_at] - 24.hours
  term.max_students = spec[:max]
  term.instructions = spec[:instructions]
  term.allow_past_starts_at = true if spec[:past]
  term.save!
  exam_terms[spec[:key]] = term
end

# Attach a sample material file to the first RoR term via Active Storage
if exam_terms[:ror_1] && !exam_terms[:ror_1].materials.attached?
  exam_terms[:ror_1].materials.attach(
    io: StringIO.new("Okruhy ke zkoušce z předmětu ROR:\n1. Architektura MVC a routování\n2. ActiveRecord asociace, validace a callbacky\n3. Autentizace (Devise) a autorizace (CanCanCan)\n4. Ransack, Kaminari, ActionText, Active Storage\n"),
    filename: "okruhy_zkouska_ror.txt",
    content_type: "text/plain"
  )
end

# 10. TermRegistrations (upcoming + past graded/ungraded)
registrations_spec = [
  # Full upcoming term DB1 (max 2 students -> S002 and S004 fill it completely so S001 sees "Obsazeno"!)
  { term: :db1_1, student: "S002", grade: nil, note: "" },
  { term: :db1_1, student: "S004", grade: nil, note: "" },

  # Other upcoming registrations
  { term: :ror_1, student: "S002", grade: nil, note: "" },
  { term: :ror_1, student: "S003", grade: nil, note: "" },
  { term: :alg_1, student: "S001", grade: nil, note: "" },
  { term: :web_1, student: "S001", grade: nil, note: "" },
  { term: :ops_1, student: "S003", grade: nil, note: "" },
  { term: :swi_1, student: "S005", grade: nil, note: "" },

  # Past term registrations (mix of graded & ungraded so teacher can grade in UI!)
  { term: :ror_past, student: "S001", grade: "Zp:Započteno",  note: "Výborně zpracovaná cvičení.", past: true },
  { term: :ror_past, student: "S003", grade: "Zp:Započteno",  note: "Splněno bez výhrad.", past: true },
  { term: :ror_past, student: "S005", grade: nil,             note: "", past: true },
  { term: :db1_past, student: "S001", grade: "Zk:Výborně",    note: "Plný počet bodů z SQL.", past: true },
  { term: :db1_past, student: "S006", grade: "Zk:Velmi dobře", note: "Drobná chyba v normalizaci.", past: true },
  { term: :alg_past, student: "S004", grade: "Zk:Dobře",      note: "Zvládnutá ústní část.", past: true },
  { term: :alg_past, student: "S005", grade: "Zk:Nevyhověl",  note: "Doporučeno zopakovat grafové algoritmy.", past: true },
  { term: :sec_past, student: "S002", grade: "Zp:Započteno",  note: "Kvalitní bezpečnostní analýza.", past: true },
  { term: :sec_past, student: "S006", grade: "Zp:Nezapočteno", note: "Chybí analýza CSRF ochrany.", past: true }
]

registrations_spec.each do |spec|
  reg = TermRegistration.find_or_initialize_by(
    exam_term: exam_terms[spec[:term]],
    student: students[spec[:student]]
  )
  reg.grade = grades[spec[:grade]] if spec[:grade]
  reg.note = spec[:note]
  reg.allow_past_term_registration = true if spec[:past]
  reg.skip_notification = true
  reg.save!
end

puts "Seed complete! Users: #{User.count}, Teachers: #{Teacher.count}, Students: #{Student.count}, Subjects: #{Subject.count}, Rooms: #{Room.count}, Grades: #{Grade.count}, ExamTerms: #{ExamTerm.count}, Registrations: #{TermRegistration.count}"
