# == Schema Information
#
# Table name: term_registrations
#
#  id            :integer          not null, primary key
#  note          :string           default("")
#  registered_at :datetime
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  exam_term_id  :integer          not null
#  grade_id      :integer
#  student_id    :integer          not null
#
# Indexes
#
#  index_term_registrations_on_exam_term_id                 (exam_term_id)
#  index_term_registrations_on_exam_term_id_and_student_id  (exam_term_id,student_id) UNIQUE
#  index_term_registrations_on_grade_id                     (grade_id)
#  index_term_registrations_on_student_id                   (student_id)
#
# Foreign Keys
#
#  exam_term_id  (exam_term_id => exam_terms.id)
#  grade_id      (grade_id => grades.id)
#  student_id    (student_id => students.id)
#
class TermRegistration < ApplicationRecord
  attr_accessor :allow_past_term_registration, :skip_notification

  belongs_to :exam_term
  belongs_to :student
  belongs_to :grade, optional: true

  before_create :set_registered_at
  after_create_commit :send_registration_email, unless: :skip_notification
  after_update_commit :send_grade_notification_email, if: :should_notify_grade?

  validates :student_id,
            uniqueness: { scope: :exam_term_id, message: :already_registered }
  validates :note, length: { maximum: 255 }

  validate :student_must_study_subject, on: :create
  validate :term_must_be_in_the_future, on: :create, unless: :allow_past_term_registration
  validate :term_capacity_not_exceeded, on: :create
  validate :single_active_term_per_subject, on: :create, unless: :allow_past_term_registration
  validate :grade_matches_subject_completion_type, if: -> { grade.present? }

  scope :graded, -> { where.not(grade_id: nil) }
  scope :ungraded, -> { where(grade_id: nil) }
  scope :upcoming, -> { joins(:exam_term).where("exam_terms.starts_at > ?", Time.current) }

  def self.ransackable_attributes(_auth_object = nil)
    %w[exam_term_id student_id grade_id note registered_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[exam_term student grade]
  end

  private

  def set_registered_at
    self.registered_at ||= Time.current
  end

  def send_registration_email
    RegistrationMailer.registered(self).deliver_later # posle mail na pozadi po zapisu
  end

  def should_notify_grade?
    !skip_notification && saved_change_to_grade_id? && grade_id.present?
  end

  def send_grade_notification_email
    RegistrationMailer.graded(self).deliver_later
  end

  def student_must_study_subject
    return if student.blank? || exam_term.blank?

    unless student.studies?(exam_term.subject)
      errors.add(:base, :student_does_not_study_subject)
    end
  end

  def term_must_be_in_the_future
    return if exam_term.blank?

    if exam_term.past?
      errors.add(:base, :cannot_register_for_past_term)
    end
  end

  def term_capacity_not_exceeded
    # pojistka kdyz uz je na terminu plno
    return if exam_term.blank?

    if exam_term.term_registrations.count >= exam_term.max_students
      errors.add(:base, :term_is_full)
    end
  end

  def single_active_term_per_subject
    # student nemuze byt zapsan na vic budoucich terminu ze stejneho predmetu
    return if student.blank? || exam_term.blank?

    has_active_term = TermRegistration
      .joins(:exam_term)
      .where(student_id: student_id, exam_terms: { subject_id: exam_term.subject_id })
      .where("exam_terms.starts_at > ?", Time.current)
      .where.not(exam_term_id: exam_term_id)
      .exists?

    if has_active_term
      errors.add(:base, :already_registered_for_subject)
    end
  end

  def grade_matches_subject_completion_type
    # aby neslo dat znamku ze zkousky u zapoctoveho predmetu a obracene
    return if grade.blank? || exam_term.blank?

    allowed = exam_term.subject.allowed_grade_types
    unless allowed.include?(grade.grade_type)
      errors.add(:grade, :incompatible_grade_type, expected: exam_term.subject.completion_type)
    end
  end
end
