# == Schema Information
#
# Table name: subjects
#
#  id              :integer          not null, primary key
#  annotation      :text             not null
#  code            :string(10)       not null
#  completion_type :string           default("Zp"), not null
#  credits         :integer          default(5), not null
#  lecture_hours   :integer          default(2), not null
#  name            :string(50)       not null
#  seminar_hours   :integer          default(2), not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#
# Indexes
#
#  index_subjects_on_code             (code) UNIQUE
#  index_subjects_on_completion_type  (completion_type)
#
class Subject < ApplicationRecord
  COMPLETION_TYPES = %w[Zp Zk Zp,Zk].freeze

  has_many :teacher_subjects, dependent: :destroy
  has_many :teachers, through: :teacher_subjects
  has_many :student_subjects, dependent: :destroy
  has_many :students, through: :student_subjects
  has_many :exam_terms, dependent: :destroy

  has_one_attached :syllabus

  accepts_nested_attributes_for :teacher_subjects, allow_destroy: true, reject_if: :all_blank

  before_validation :normalize_code

  validates :code,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { in: 2..10 },
            format: { with: /\A[A-Z0-9]{2,10}\z/, message: :invalid_subject_code }
  validates :name, presence: true, length: { in: 3..50 }
  validates :credits,
            presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 30 }
  validates :lecture_hours,
            presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 20 }
  validates :seminar_hours,
            presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 20 }
  validates :completion_type, presence: true, inclusion: { in: COMPLETION_TYPES }
  validates :annotation, presence: true, length: { minimum: 10 }

  scope :ordered, -> { order(:code) }
  scope :taught_by, ->(teacher) { joins(:teacher_subjects).where(teacher_subjects: { teacher_id: teacher.id }) }
  scope :studied_by, ->(student) { joins(:student_subjects).where(student_subjects: { student_id: student.id }) }

  def allowed_grade_types
    completion_type.to_s.split(",")
  end

  def display_label
    "#{code} – #{name}"
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[code name credits lecture_hours seminar_hours completion_type created_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[teachers students exam_terms]
  end

  private

  def normalize_code
    self.code = code.to_s.strip.upcase if code.present?
  end
end
