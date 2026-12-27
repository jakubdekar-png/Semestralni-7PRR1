# == Schema Information
#
# Table name: grades
#
#  id         :integer          not null, primary key
#  grade_type :string           default("Zp"), not null
#  label      :string(20)       not null
#  passing    :boolean          default(TRUE), not null
#  sort_order :integer          default(0), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_grades_on_grade_type            (grade_type)
#  index_grades_on_label_and_grade_type  (label,grade_type) UNIQUE
#
class Grade < ApplicationRecord
  GRADE_TYPES = %w[Zp Zk].freeze

  has_many :term_registrations, dependent: :nullify

  validates :label, presence: true, length: { in: 2..20 }, uniqueness: { scope: :grade_type }
  validates :grade_type, presence: true, inclusion: { in: GRADE_TYPES }
  validates :sort_order, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :ordered, -> { order(:grade_type, :sort_order, :label) }
  scope :for_completion, ->(completion_type) { where(grade_type: completion_type.to_s.split(",")).ordered }

  def display_label
    "#{label} (#{grade_type})"
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[label grade_type passing sort_order]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[term_registrations]
  end
end
