class ExamTermsController < ApplicationController
  load_and_authorize_resource except: [ :index, :show ]

  def index
    authorize! :read, ExamTerm

    base_scope = ExamTerm.accessible_by(current_ability)
    @timeframe = params[:timeframe].presence || "all"

    base_scope = case @timeframe
                 when "upcoming" then base_scope.upcoming
                 when "past" then base_scope.past
                 else base_scope
                 end

    @q = base_scope.ransack(params[:q])
    @q.sorts = "starts_at asc" if @q.sorts.empty?

    @exam_terms = @q.result(distinct: true)
      .includes(:subject, :room, :teacher, :term_registrations)
      .page(params[:page])
      .per(8)

    @filter_subjects = Subject.accessible_by(current_ability).ordered
    @filter_rooms = Room.ordered

    if current_user.student? && current_user.student.present?
      student = current_user.student
      student_regs = student.term_registrations.includes(:exam_term).to_a
      @student_registrations_by_term = student_regs.index_by(&:exam_term_id)
      @student_active_subject_ids = student_regs
        .select { |r| r.exam_term.upcoming? }
        .map { |r| r.exam_term.subject_id }
        .uniq
    end
  end

  def show
    @exam_term = ExamTerm
      .includes(:subject, :room, :teacher, term_registrations: :student)
      .find(params[:id])
    authorize! :read, @exam_term

    @available_grades = Grade.for_completion(@exam_term.subject.completion_type)
    if current_user.student? && current_user.student.present?
      @my_registration = @exam_term.term_registrations.find { |r| r.student_id == current_user.student.id }
    end
  end

  def new
    @exam_term.teacher = current_user.teacher if current_user.teacher?
    @exam_term.starts_at ||= 7.days.from_now.change(hour: 9, min: 0)
    @exam_term.max_students ||= 20
    load_form_collections
  end

  def edit
    load_form_collections
  end

  def create
    @exam_term.teacher = current_user.teacher if current_user.teacher?

    if @exam_term.save
      redirect_to @exam_term, notice: t("flash.exam_terms.created")
    else
      load_form_collections
      render :new, status: :unprocessable_content
    end
  end

  def update
    attributes = exam_term_params
    new_materials = attributes.delete(:materials)

    if @exam_term.update(attributes)
      @exam_term.materials.attach(new_materials) if new_materials.present? # pripoji nove prilohy bez smazani starych
      redirect_to @exam_term, notice: t("flash.exam_terms.updated")
    else
      load_form_collections
      render :edit, status: :unprocessable_content
    end
  end

  def grade
    authorize! :grade, @exam_term

    if @exam_term.update(grade_params)
      redirect_to @exam_term, notice: t("flash.exam_terms.graded")
    else
      @available_grades = Grade.for_completion(@exam_term.subject.completion_type)
      render :show, status: :unprocessable_content
    end
  end

  def send_reminder
    authorize! :send_reminder, @exam_term

    registrations = @exam_term.term_registrations.includes(student: :user)
    registrations.each do |registration|
      RegistrationMailer.term_reminder(@exam_term, registration.student).deliver_later # rozesle pripominky na pozadi
    end

    redirect_to @exam_term, notice: t("flash.exam_terms.reminder_sent", count: registrations.size)
  end

  def destroy
    @exam_term.destroy
    redirect_to exam_terms_path, notice: t("flash.exam_terms.destroyed")
  end

  private

  def load_form_collections
    @available_subjects = if current_user.teacher? && current_user.teacher.present?
                            current_user.teacher.subjects.ordered
                          else
                            Subject.ordered
                          end
    @available_rooms = Room.ordered
    @available_teachers = Teacher.ordered
    @available_grades = @exam_term.subject.present? ? Grade.for_completion(@exam_term.subject.completion_type) : Grade.ordered
  end

  def exam_term_params
    permitted = [
      :subject_id,
      :room_id,
      :starts_at,
      :registration_deadline,
      :max_students,
      :note,
      :instructions,
      { materials: [] },
      { term_registrations_attributes: [ :id, :grade_id, :note, :_destroy ] }
    ]
    permitted << :teacher_id if current_user.admin?
    params.require(:exam_term).permit(permitted)
  end

  def grade_params
    params.require(:exam_term).permit(
      term_registrations_attributes: [ :id, :grade_id, :note, :_destroy ]
    )
  end
end
