# == Schema Information
#
# Table name: student_subjects
#
#  id         :integer          not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  student_id :integer          not null
#  subject_id :integer          not null
#
# Indexes
#
#  index_student_subjects_on_student_id                 (student_id)
#  index_student_subjects_on_student_id_and_subject_id  (student_id,subject_id) UNIQUE
#  index_student_subjects_on_subject_id                 (subject_id)
#
# Foreign Keys
#
#  student_id  (student_id => students.id)
#  subject_id  (subject_id => subjects.id)
#
class StudentSubject < ApplicationRecord
  belongs_to :student
  belongs_to :subject

  validates :student_id, uniqueness: { scope: :subject_id }
end
