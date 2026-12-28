class TermRegistrationsController < ApplicationController
  def index
    authorize! :read, TermRegistration

    base_scope = TermRegistration.accessible_by(current_ability)
    @q = base_scope.ransack(params[:q])
    @q.sorts = "exam_term_starts_at desc" if @q.sorts.empty?

    includes_list = [ :grade, { exam_term: [ :subject, :room, :teacher ] } ]
    includes_list << :student unless current_user.student?

    @term_registrations = @q.result(distinct: true)
      .includes(*includes_list)
      .page(params[:page])
      .per(10)
  end

  def create
    @exam_term = ExamTerm.find(params[:exam_term_id])
    @term_registration = @exam_term.term_registrations.build(student: current_user.student)
    authorize! :create, @term_registration

    if @term_registration.save
      redirect_back fallback_location: exam_terms_path, notice: t("flash.term_registrations.created")
    else
      redirect_back fallback_location: exam_terms_path, alert: @term_registration.errors.full_messages.to_sentence
    end
  end

  def destroy
    @term_registration = TermRegistration.includes(:exam_term).find(params[:id])
    authorize! :destroy, @term_registration

    # z probehleho nebo ohodnoceneho terminu uz se student nemuze odhlasit
    if @term_registration.exam_term.past? || @term_registration.grade_id.present?
      redirect_back fallback_location: exam_terms_path, alert: t("flash.term_registrations.cannot_unregister_past")
      return
    end

    @term_registration.destroy
    redirect_back fallback_location: exam_terms_path, notice: t("flash.term_registrations.destroyed")
  end
end
