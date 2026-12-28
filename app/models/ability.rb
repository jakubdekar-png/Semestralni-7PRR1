# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    return unless user.present?

    if user.admin?
      can :manage, :all # admin muze vsechno vcetne ciselniku
      return
    end

    can :read, :dashboard

    if user.teacher? && user.teacher.present?
      # pedagog vidi jen svoje predmety a muze vypisovat/hodnotit svoje terminy
      teacher = user.teacher
      taught_subject_ids = teacher.subject_ids

      can :read, Subject, id: taught_subject_ids
      can :read, Room
      can :read, Grade

      can :read, ExamTerm, subject_id: taught_subject_ids
      can :create, ExamTerm
      can [ :update, :destroy, :grade, :send_reminder ], ExamTerm,
          teacher_id: teacher.id,
          subject_id: taught_subject_ids

      can [ :read, :update ], TermRegistration, exam_term: { teacher_id: teacher.id }
    elsif user.student? && user.student.present?
      # student jen cte sve predmety a zapisuje/odhlasuje se na terminy
      student = user.student
      studied_subject_ids = student.subject_ids

      can :read, Subject, id: studied_subject_ids
      can :read, Room

      can :read, ExamTerm, subject_id: studied_subject_ids

      can [ :read, :create, :destroy ], TermRegistration, student_id: student.id
    end
  end
end
