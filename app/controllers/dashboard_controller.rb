class DashboardController < ApplicationController
  def index
    authorize! :read, :dashboard

    @subjects_scope = Subject.accessible_by(current_ability)
    @terms_scope = ExamTerm.accessible_by(current_ability)
    @registrations_scope = TermRegistration.accessible_by(current_ability)

    # zakladni pocty a soucty pro karty nahore na dashboardu
    @subjects_count = @subjects_scope.count
    @total_credits = @subjects_scope.sum(:credits)
    @upcoming_terms_count = @terms_scope.upcoming.count
    @past_terms_count = @terms_scope.past.count
    @upcoming_capacity_sum = @terms_scope.upcoming.sum(:max_students)
    @registrations_count = @registrations_scope.count
    @passing_grades_count = @registrations_scope.joins(:grade).where(grades: { passing: true }).count
    @graded_count = @registrations_scope.graded.count

    # rozpady pres joins + group na prehledove boxy
    @terms_by_subject = @terms_scope
      .joins(:subject)
      .group("subjects.code", "subjects.name")
      .count
      .sort_by { |(_, _), count| -count }

    @capacity_by_room = @terms_scope
      .upcoming
      .joins(:room)
      .group("rooms.code")
      .sum(:max_students)
      .sort_by { |_, sum| -sum }

    @grades_breakdown = @registrations_scope
      .joins(:grade)
      .group("grades.label", "grades.passing")
      .count
      .sort_by { |(_, _), count| -count }

    # nejblizsi terminy - includes aby nevznikaly N+1 dotazy (hlida bullet)
    @upcoming_terms = @terms_scope
      .upcoming
      .includes(:subject, :room, :teacher, :term_registrations)
      .limit(5)

    # posledni zapisy studentu, taky pres includes
    @recent_registrations = @registrations_scope
      .includes(:grade, :student, exam_term: [ :subject, :room ])
      .order(created_at: :desc)
      .limit(5)
  end
end
