# == Schema Information
#
# Table name: teachers
#
#  id           :integer          not null, primary key
#  department   :string
#  first_name   :string(30)       not null
#  last_name    :string(30)       not null
#  teacher_code :string(20)       not null
#  title_after  :string(20)       default("")
#  title_before :string(20)       default("")
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :integer          not null
#
# Indexes
#
#  index_teachers_on_last_name     (last_name)
#  index_teachers_on_teacher_code  (teacher_code) UNIQUE
#  index_teachers_on_user_id       (user_id) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class Teacher < ApplicationRecord
  belongs_to :user
  has_many :teacher_subjects, dependent: :destroy
  has_many :subjects, through: :teacher_subjects
  has_many :exam_terms, dependent: :restrict_with_error

  before_validation :normalize_teacher_code

  validates :teacher_code,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { in: 3..20 },
            format: { with: /\AP\d{3,6}\z/, message: :invalid_teacher_code }
  validates :first_name, presence: true, length: { in: 2..30 }
  validates :last_name, presence: true, length: { in: 2..30 }

  scope :ordered, -> { order(:last_name, :first_name) }

  def full_name
    "#{first_name} #{last_name}"
  end

  def full_name_with_titles
    parts = []
    parts << title_before.strip if title_before.present?
    parts << full_name
    name = parts.join(" ")
    title_after.present? ? "#{name}, #{title_after.strip}" : name
  end

  def teaches?(subject)
    teacher_subjects.exists?(subject_id: subject.id)
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[teacher_code first_name last_name department]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[subjects exam_terms]
  end

  private

  def normalize_teacher_code
    self.teacher_code = teacher_code.to_s.strip.upcase if teacher_code.present?
  end
end
