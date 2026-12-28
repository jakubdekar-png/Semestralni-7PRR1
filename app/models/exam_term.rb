# == Schema Information
#
# Table name: exam_terms
#
#  id                    :integer          not null, primary key
#  max_students          :integer          not null
#  note                  :string(255)      default(""), not null
#  registration_deadline :datetime
#  starts_at             :datetime         not null
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  room_id               :integer          not null
#  subject_id            :integer          not null
#  teacher_id            :integer          not null
#
# Indexes
#
#  index_exam_terms_on_room_id                   (room_id)
#  index_exam_terms_on_starts_at                 (starts_at)
#  index_exam_terms_on_subject_id                (subject_id)
#  index_exam_terms_on_subject_id_and_starts_at  (subject_id,starts_at)
#  index_exam_terms_on_teacher_id                (teacher_id)
#
# Foreign Keys
#
#  room_id     (room_id => rooms.id)
#  subject_id  (subject_id => subjects.id)
#  teacher_id  (teacher_id => teachers.id)
#
class ExamTerm < ApplicationRecord
  attr_accessor :allow_past_starts_at

  belongs_to :room
  belongs_to :teacher
  belongs_to :subject

  has_many :term_registrations, dependent: :destroy
  has_many :students, through: :term_registrations

  has_rich_text :instructions
  has_many_attached :materials

  accepts_nested_attributes_for :term_registrations, allow_destroy: true, reject_if: :all_blank

  before_validation :set_default_registration_deadline, on: :create

  validates :starts_at, presence: true
  validates :registration_deadline,
            comparison: { less_than: :starts_at, message: :must_be_before_starts_at },
            allow_nil: true
  validates :max_students,
            presence: true,
            numericality: { only_integer: true, greater_than: 0 }
  validates :note, length: { maximum: 255 }

  validate :starts_at_must_be_in_the_future, if: :validate_future_starts_at?
  validate :max_students_within_room_capacity
  validate :teacher_must_teach_subject

  scope :upcoming, -> { where("starts_at > ?", Time.current).order(starts_at: :asc) }
  scope :past, -> { where("starts_at <= ?", Time.current).order(starts_at: :desc) }
  scope :for_teacher, ->(teacher) { where(subject_id: teacher.subject_ids) }
  scope :for_student, ->(student) { where(subject_id: student.subject_ids) }

  def past?
    starts_at.present? && starts_at <= Time.current
  end

  def upcoming?
    starts_at.present? && starts_at > Time.current
  end

  def registrations_count
    term_registrations.loaded? ? term_registrations.length : term_registrations.count
  end

  def remaining_spots
    [ max_students - registrations_count, 0 ].max
  end

  def full?
    registrations_count >= max_students
  end

  def registration_open?
    upcoming? && (registration_deadline.blank? || Time.current <= registration_deadline)
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[starts_at registration_deadline max_students note room_id subject_id teacher_id created_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[room subject teacher students term_registrations]
  end

  private

  def set_default_registration_deadline
    # kdyz ucitel nezada uzaverku tak dame 24h pred zacatkem
    return if registration_deadline.present? || starts_at.blank?

    self.registration_deadline = starts_at - 24.hours
  end

  def validate_future_starts_at?
    return false if allow_past_starts_at

    new_record? || will_save_change_to_starts_at?
  end

  def starts_at_must_be_in_the_future
    # termin nesmi byt v minulosti (vyjimka jen pro seedy)
    return if starts_at.blank?

    if starts_at <= Time.current
      errors.add(:starts_at, :must_be_in_the_future)
    end
  end

  def max_students_within_room_capacity
    # hlidani kapacity mistnosti aby se nevypisovalo vic lidi nez se vejde
    return if max_students.blank? || room.blank?

    if max_students > room.capacity
      errors.add(:max_students, :exceeds_room_capacity, capacity: room.capacity)
    end
  end

  def teacher_must_teach_subject
    # pedagog muze vypsat termin jen u sveho predmetu
    return if teacher.blank? || subject.blank?

    unless teacher.teaches?(subject)
      errors.add(:subject, :teacher_does_not_teach_subject)
    end
  end
end
