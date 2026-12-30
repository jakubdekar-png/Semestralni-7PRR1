# OSU Termíny – Portál pro správu termínů zápočtů a zkoušek

Webová aplikace v **Ruby on Rails 8.1** (postavená na startovní šabloně `osu-rails-starter`) řešící evidenci předmětů, místností, hodnocení, vypisování termínů zápočtů/zkoušek pedagogy a přihlašování studentů na termíny.

## Databázový model (ERD)

![ERD diagram databáze](erd.png)

---

## Spuštění aplikace

### 1. Pomocí kurzovního Docker image (`osu-rails-starter`)

1. Stažení kurzovního image (pokud ještě není v Dockeru stažený):
   ```bash
   docker pull registry.gitlab.railsformers.com/osu/osu-rails-starter:2026.2
   ```

2. Doinstalování přidaného vývojového gemu (`rails_db` do `.gems/`), příprava databáze (migrace + seedy) a spuštění serveru ze složky projektu:

   **Linux / macOS / WSL:**
   ```bash
   ./run.sh bundle install
   ./run.sh bin/rails db:prepare
   ./run.sh
   ```

   **Windows (PowerShell / cmd):**
   ```powershell
   .\win_rails.bat bundle install
   .\win_rails.bat bin/rails db:prepare
   .\win_rails.bat
   ```

   **Windows (Git Bash):**
   ```bash
   winpty bash ./win_bash_rails.sh bundle install
   winpty bash ./win_bash_rails.sh bin/rails db:prepare
   winpty bash ./win_bash_rails.sh
   ```

### 2. Pomocí lokálního Ruby / Rails
```bash
bundle install
bundle exec rails db:prepare
bundle exec rails tailwindcss:build
bundle exec rails server
```

### Dostupné adresy (ve vývojovém prostředí)
- **Aplikace:** http://localhost:3000
- **Odeslané e-maily (`letter_opener_web`):** http://localhost:3000/letter_opener
- **Prohlížeč databáze (`rails_db`):** http://localhost:3000/rails/db

### Spuštění testů (RSpec)
```bash
# Docker (Linux / macOS / WSL)
./run.sh bundle exec rspec

# Docker (Windows)
.\win_rails.bat bundle exec rspec

# Lokálně
bundle exec rspec
```

---

## Přihlašovací údaje pro každou roli

Heslo pro všechny ukázkové účty je **`heslo123`**.

| Role | E-mail | Heslo | Kód / Popis |
|---|---|---|---|
| **Administrátor** | `admin@osu.cz` | `heslo123` | Plný přístup ke všem sekcím a číselníkům |
| **Pedagog** | `pedagog1@osu.cz` | `heslo123` | `P001` – doc. Ing. Jan Novák, Ph.D. (ROR, SWI, WEB) |
| **Pedagog** | `pedagog2@osu.cz` | `heslo123` | `P002` – Mgr. Petra Svobodová, Ph.D. (DB1, SEC, ROR) |
| **Pedagog** | `pedagog3@osu.cz` | `heslo123` | `P003` – Ing. Martin Dvořák (MAT, ALG) |
| **Pedagog** | `pedagog4@osu.cz` | `heslo123` | `P004` – RNDr. Eva Černá, Ph.D. (OPS, NET) |
| **Pedagog** | `pedagog5@osu.cz` | `heslo123` | `P005` – prof. RNDr. Tomáš Procházka, CSc. (ALG, SWI, SEC) |
| **Student** | `student1@osu.cz` | `heslo123` | `S001` – Lukáš Král (ROR, DB1, ALG, WEB, SWI) |
| **Student** | `student2@osu.cz` | `heslo123` | `S002` – Tereza Malá (ROR, DB1, WEB, MAT, SEC) |
| **Student** | `student3@osu.cz` | `heslo123` | `S003` – Jakub Veselý (ROR, SWI, OPS, NET, SEC) |
| **Student** | `student4@osu.cz` | `heslo123` | `S004` – Karolína Horáková (DB1, ALG, MAT, WEB) |
| **Student** | `student5@osu.cz` | `heslo123` | `S005` – Ondřej Beneš (ROR, ALG, OPS, NET, SWI) |
| **Student** | `student6@osu.cz` | `heslo123` | `S006` – Klára Fialová (DB1, MAT, SEC, WEB) |

---

## Hodnocení semestrálního projektu (přehled splnění bodů)

1. **Alespoň 5 databázových tabulek a modelů (spojovací tabulky nejsou počítány)** — **Řešeno**
   - 7 hlavních tabulek a modelů (mimo 3 spojovacích): `User` (`app/models/user.rb:1`), `Teacher` (`app/models/teacher.rb:1`), `Student` (`app/models/student.rb:1`), `Room` (`app/models/room.rb:1`), `Subject` (`app/models/subject.rb:1`), `Grade` (`app/models/grade.rb:1`), `ExamTerm` (`app/models/exam_term.rb:1`).
   - Spojovací tabulky a modely: `TeacherSubject` (`app/models/teacher_subject.rb:1`), `StudentSubject` (`app/models/student_subject.rb:1`), `TermRegistration` (`app/models/term_registration.rb:1`).
   - Migrace: `db/migrate/20261101100001_devise_create_users.rb` až `db/migrate/20261101100010_create_term_registrations.rb`.

2. **Propojení modelů asociacemi s vhodně zvolenými dependencemi** — **Řešeno**
   - **2a (`belongs_to` a `has_many`)**: `app/models/exam_term.rb:33-37`, `app/models/room.rb:18` (`dependent: :restrict_with_error`), `app/models/teacher.rb:30` (`dependent: :restrict_with_error`), `app/models/grade.rb:21` (`dependent: :nullify`), `app/models/subject.rb:28` (`dependent: :destroy`).
   - **2b (M:N pomocí `has_many :through`)**: `app/models/teacher.rb:28-29`, `app/models/student.rb:28-31`, `app/models/subject.rb:24-27`, `app/models/exam_term.rb:37-38`.
   - **2c (`has_one`)**: `app/models/user.rb:26-27` (`has_one :teacher, dependent: :destroy`, `has_one :student, dependent: :destroy`).

3. **Využití alespoň 4 různých typů validací** — **Řešeno** (využito všech 7 uvedených typů)
   - `presence`: `app/models/exam_term.rb:47`, `app/models/room.rb:22-28`, `app/models/subject.rb:36-52`
   - `uniqueness`: `app/models/room.rb:24`, `app/models/subject.rb:38`, `app/models/term_registration.rb:38-39`
   - `comparison`: `app/models/exam_term.rb:48-50` (`registration_deadline < starts_at`)
   - `acceptance`: `app/models/student.rb:45` (`gdpr_consent`)
   - `format`: `app/models/room.rb:26`, `app/models/subject.rb:40`, `app/models/teacher.rb:38`, `app/models/student.rb:39`
   - `length`: `app/models/room.rb:25-27`, `app/models/subject.rb:39-41`, `app/models/exam_term.rb:54`
   - `numericality`: `app/models/room.rb:28-30`, `app/models/subject.rb:42-50`, `app/models/exam_term.rb:51-53`

4. **Definování vlastní chybové hlášky u některé z validací** — **Řešeno**
   - `app/models/room.rb:26` (`message: :invalid_room_code`), `app/models/subject.rb:40` (`message: :invalid_subject_code`), `app/models/exam_term.rb:49` (`message: :must_be_before_starts_at`), `app/models/term_registration.rb:39` (`message: :already_registered`), překlady v `config/locales/cs.yml:223-260`.

5. **Využití alespoň 2 vlastních metod pro validaci** — **Řešeno** (celkem 7 vlastních validačních metod)
   - `ExamTerm`: `starts_at_must_be_in_the_future`, `max_students_within_room_capacity`, `teacher_must_teach_subject` (`app/models/exam_term.rb:56-58`, implementace `app/models/exam_term.rb:106-130`).
   - `TermRegistration`: `student_must_study_subject`, `term_must_be_in_the_future`, `term_capacity_not_exceeded`, `single_active_term_per_subject`, `grade_matches_subject_completion_type` (`app/models/term_registration.rb:42-46`, implementace `app/models/term_registration.rb:78-122`).

6. **Použití alespoň 2 callbacků a 2 scopů, které aplikace opravdu využívá** — **Řešeno**
   - Callbacky:
     - `before_validation :normalize_code` (`app/models/room.rb:20`, `app/models/subject.rb:34`)
     - `before_validation :set_default_registration_deadline` (`app/models/exam_term.rb:45`)
     - `before_create :set_registered_at` (`app/models/term_registration.rb:34`)
     - `after_create_commit :send_registration_email` a `after_update_commit :send_grade_notification_email` (`app/models/term_registration.rb:35-36`)
   - Scopy (využívané v `DashboardController`, `ExamTermsController`, `SubjectsController`):
     - `ExamTerm.upcoming`, `ExamTerm.past` (`app/models/exam_term.rb:60-61`)
     - `TermRegistration.graded`, `TermRegistration.upcoming` (`app/models/term_registration.rb:48-50`)
     - `Grade.for_completion` (`app/models/grade.rb:28`)
     - `Subject.ordered`, `Room.ordered` (`app/models/subject.rb:54`, `app/models/room.rb:32`)

7. **Využití ActionText (`rich_text`) ve view a modelu** — **Řešeno**
   - Model: `app/models/exam_term.rb:40` (`has_rich_text :instructions`).
   - Formulář: `app/views/exam_terms/_form.html.erb:53` (`f.rich_text_area :instructions`).
   - Zobrazení: `app/views/exam_terms/show.html.erb:72-79`.

8. **Možnost nahrávat soubory pomocí Active Storage** — **Řešeno**
   - Materiály u termínů: `app/models/exam_term.rb:41` (`has_many_attached :materials`), nahrávání `app/views/exam_terms/_form.html.erb:56-59`, stažení `app/views/exam_terms/show.html.erb:84-96`.
   - Sylabus u předmětů: `app/models/subject.rb:30` (`has_one_attached :syllabus`), nahrávání `app/views/subjects/_form.html.erb:12`, stažení `app/views/subjects/show.html.erb:41-47`.

9. **Využití nested attributes v některém z formulářů** — **Řešeno**
   - Hromadné hodnocení studentů na termínu: `app/models/exam_term.rb:43` (`accepts_nested_attributes_for :term_registrations`), controller `app/controllers/exam_terms_controller.rb:86-95` a `app/controllers/exam_terms_controller.rb:141-145`, formulář `app/views/exam_terms/show.html.erb:114-169` (`f.simple_fields_for :term_registrations`).
   - Přiřazení pedagogů k předmětu: `app/models/subject.rb:32` (`accepts_nested_attributes_for :teacher_subjects`), formulář `app/views/subjects/_form.html.erb:16-34`.

10. **Přihlašování a odhlašování do aplikace** — **Řešeno**
    - Devise v `app/models/user.rb:20`, routy `config/routes.rb:2`, vyžadování přihlášení pro celý systém `app/controllers/application_controller.rb:5`, přihlašovací stránka `app/views/devise/sessions/new.html.erb:1`, tlačítko odhlášení (`button_to ... method: :delete`) v `app/views/shared/_navbar.html.erb:27`.

11. **Definována práva pro všechny akce (CanCanCan)** — **Řešeno**
    - **11a (alespoň 2 role)**: 3 role (`student`, `teacher`, `admin`) v `app/models/user.rb:22` a `app/models/ability.rb:1-41`.
    - **11b (všechny akce autorizovány)**: globální pojistka `check_authorization unless: :devise_controller?` v `app/controllers/application_controller.rb:6` + `load_and_authorize_resource` / `authorize!` ve všech controllerech.
    - **11c (nepovolené akce se v UI nezobrazí)**: podmíněné renderování přes `can?(...)` v `app/views/shared/_nav_links.html.erb:1-36`, `app/views/exam_terms/index.html.erb:25,144-162`, `app/views/exam_terms/show.html.erb:25-42,101`, `app/views/subjects/index.html.erb:19,109-114`, `app/views/rooms/index.html.erb:8,59-64`, `app/views/grades/index.html.erb:8,39-44`.
    - **11d (srozumitelná hláška při přístupu bez oprávnění)**: `rescue_from CanCan::AccessDenied` v `app/controllers/application_controller.rb:8-10` s překladem `config/locales/cs.yml:11`.

12. **Vlastní e-mail odeslaný na pozadí pomocí `deliver_later`** — **Řešeno**
    - Vlastní mailer `app/mailers/registration_mailer.rb:1-44` (`registered`, `graded`, `term_reminder`) + HTML a text šablony v `app/views/registration_mailer/`.
    - Odesílání přes `deliver_later`: `app/models/term_registration.rb:67` (potvrzení zápisu studenta), `app/models/term_registration.rb:75` (oznámení nového hodnocení), `app/controllers/exam_terms_controller.rb:101` (ruční odeslání připomínky termínu).

13. **CRUD hlavních modelů z UI včetně zobrazení chyb validací** — **Řešeno**
    - Plný CRUD přes `SimpleForm` se zobrazením `error_notification` a chyb u polí (`status: :unprocessable_content`): `ExamTerms` (`app/controllers/exam_terms_controller.rb`), `Subjects` (`app/controllers/subjects_controller.rb`), `Rooms` (`app/controllers/rooms_controller.rb`), `Grades` (`app/controllers/grades_controller.rb`) a zápisy `TermRegistrations` (`app/controllers/term_registrations_controller.rb`).

14. **Využití překladů v aplikaci (I18n)** — **Řešeno**
    - **14a (ve view)**: `config/locales/cs.yml:1-155` a `config/locales/devise.cs.yml:1-18`, používáno napříč všemi šablonami přes `t(...)`.
    - **14b (v chybové hlášce)**: `config/locales/cs.yml:11` (`errors.access_denied`) a `config/locales/cs.yml:223-260` (`activerecord.errors.models.*`).
    - **14c (u názvů modelů a atributů)**: `config/locales/cs.yml:156-222` (`activerecord.models` a `activerecord.attributes`).

15. **Filtry v UI pomocí Ransack** — **Řešeno**
    - **15a (filtrování dle atributů tabulky)**: `app/views/exam_terms/index.html.erb:70-80` (`note_cont`, `starts_at_gteq`), `app/views/subjects/index.html.erb:32-45` (`code_cont`, `name_cont`, `completion_type_eq`), `app/views/rooms/index.html.erb:14-31`.
    - **15b (filtrování dle navázané asociace)**: `app/views/exam_terms/index.html.erb:55-68` (`subject_id_eq`, `room_id_eq`, `teacher_last_name_cont`), `app/views/subjects/index.html.erb:47-50` (`teachers_last_name_cont`).
    - **15c (řazení / `sort_link`)**: `app/views/exam_terms/index.html.erb:95-99`, `app/views/subjects/index.html.erb:60-63`, `app/views/rooms/index.html.erb:40-43`, `app/views/term_registrations/index.html.erb:18`.

16. **Stránkování alespoň na 2 místech v aplikaci (Kaminari)** — **Řešeno** (na 5 místech)
    - `app/controllers/exam_terms_controller.rb:21` + `app/views/exam_terms/index.html.erb:173`
    - `app/controllers/subjects_controller.rb:12` + `app/views/subjects/index.html.erb:122`
    - `app/controllers/rooms_controller.rb:12` + `app/views/rooms/index.html.erb:74`
    - `app/controllers/grades_controller.rb:8` + `app/views/grades/index.html.erb:54`
    - `app/controllers/term_registrations_controller.rb:14` + `app/views/term_registrations/index.html.erb:71`

17. **Přehled / statistika (dashboard) nad ActiveRecord dotazy + bez N+1 dotazů** — **Řešeno**
    - **17a (`where`)**: `app/controllers/dashboard_controller.rb:12-16` (`upcoming`, `past`, `where(grades: { passing: true })`).
    - **17b (`joins`)**: `app/controllers/dashboard_controller.rb:16,21,28,34`.
    - **17c (`count`, `sum`, `group`)**: `app/controllers/dashboard_controller.rb:10-36` (`count`, `sum(:credits)`, `sum(:max_students)`, `group("subjects.code", "subjects.name").count`, `group("rooms.code").sum(:max_students)`, `group("grades.label", "grades.passing").count`).
    - **17d (prevence N+1 přes `includes` + zapnutý gem `Bullet`)**: `app/controllers/dashboard_controller.rb:42,47`, `app/controllers/exam_terms_controller.rb:20,29,40`, `app/controllers/subjects_controller.rb:11,17,22`, `app/controllers/term_registrations_controller.rb:13`, `app/controllers/rooms_controller.rb:11,20`, `config/environments/development.rb:14-18`.
