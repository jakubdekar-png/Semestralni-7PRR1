class GradesController < ApplicationController
  load_and_authorize_resource except: [ :index ]

  def index
    authorize! :read, Grade

    @grades = Grade.accessible_by(current_ability)
      .ordered
      .page(params[:page])
      .per(10)
  end

  def new; end

  def edit; end

  def create
    if @grade.save
      redirect_to grades_path, notice: t("flash.grades.created")
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @grade.update(grade_params)
      redirect_to grades_path, notice: t("flash.grades.updated")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @grade.destroy
    redirect_to grades_path, notice: t("flash.grades.destroyed")
  end

  private

  def grade_params
    params.require(:grade).permit(:label, :grade_type, :passing, :sort_order)
  end
end
