# == Schema Information
#
# Table name: students
#
#  id            :integer          not null, primary key
#  first_name    :string(30)       not null
#  gdpr_consent  :boolean          default(FALSE), not null
#  last_name     :string(30)       not null
#  student_code  :string(10)       not null
#  study_program :string
#  study_year    :integer          default(1), not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  user_id       :integer          not null
#
# Indexes
#
#  index_students_on_last_name     (last_name)
#  index_students_on_student_code  (student_code) UNIQUE
#  index_students_on_user_id       (user_id) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class Student < ApplicationRecord
  belongs_to :user
  has_many :student_subjects, dependent: :destroy
  has_many :subjects, through: :student_subjects
  has_many :term_registrations, dependent: :destroy
  has_many :exam_terms, through: :term_registrations

  before_validation :normalize_student_code

  validates :student_code,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { in: 3..10 },
            format: { with: /\AS\d{3,6}\z/, message: :invalid_student_code }
  validates :first_name, presence: true, length: { in: 2..30 }
  validates :last_name, presence: true, length: { in: 2..30 }
  validates :study_year,
            presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 6 }
  validates :gdpr_consent, acceptance: { accept: true, message: :must_be_accepted }, on: :create

  scope :ordered, -> { order(:last_name, :first_name) }

  def full_name
    "#{first_name} #{last_name}"
  end

  def studies?(subject)
    student_subjects.exists?(subject_id: subject.id)
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[student_code first_name last_name study_program study_year]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[subjects exam_terms term_registrations]
  end

  private

  def normalize_student_code
    self.student_code = student_code.to_s.strip.upcase if student_code.present?
  end
end
