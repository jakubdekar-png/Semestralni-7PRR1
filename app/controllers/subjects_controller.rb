class SubjectsController < ApplicationController
  load_and_authorize_resource except: [ :index ]

  def index
    authorize! :read, Subject

    @q = Subject.accessible_by(current_ability).ransack(params[:q])
    @q.sorts = "code asc" if @q.sorts.empty?

    @subjects = @q.result(distinct: true)
      .includes(:teachers, :exam_terms, :syllabus_attachment)
      .page(params[:page])
      .per(8)
  end

  def show
    @subject = Subject.includes(:teachers, :students, syllabus_attachment: :blob).find(params[:id])
    authorize! :read, @subject

    @exam_terms = @subject.exam_terms
      .accessible_by(current_ability)
      .includes(:room, :teacher, :term_registrations)
      .order(starts_at: :desc)
  end

  def new
    @subject.teacher_subjects.build
    @teachers = Teacher.ordered
  end

  def edit
    @subject.teacher_subjects.build
    @teachers = Teacher.ordered
  end

  def create
    if @subject.save
      redirect_to @subject, notice: t("flash.subjects.created")
    else
      @subject.teacher_subjects.build if @subject.teacher_subjects.empty?
      @teachers = Teacher.ordered
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @subject.update(subject_params)
      redirect_to @subject, notice: t("flash.subjects.updated")
    else
      @teachers = Teacher.ordered
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @subject.destroy
    redirect_to subjects_path, notice: t("flash.subjects.destroyed")
  end

  private

  def subject_params
    params.require(:subject).permit(
      :code,
      :name,
      :credits,
      :lecture_hours,
      :seminar_hours,
      :completion_type,
      :annotation,
      :syllabus,
      teacher_subjects_attributes: [ :id, :teacher_id, :_destroy ]
    )
  end
end
