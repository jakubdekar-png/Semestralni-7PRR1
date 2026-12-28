class RoomsController < ApplicationController
  load_and_authorize_resource except: [ :index ]

  def index
    authorize! :read, Room

    @q = Room.accessible_by(current_ability).ransack(params[:q])
    @q.sorts = "code asc" if @q.sorts.empty?

    @rooms = @q.result(distinct: true)
      .includes(:exam_terms)
      .page(params[:page])
      .per(8)
  end

  def show
    @upcoming_terms = @room.exam_terms
      .accessible_by(current_ability)
      .upcoming
      .includes(:subject, :teacher, :term_registrations)
  end

  def new; end

  def edit; end

  def create
    if @room.save
      redirect_to @room, notice: t("flash.rooms.created")
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @room.update(room_params)
      redirect_to @room, notice: t("flash.rooms.updated")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    if @room.destroy
      redirect_to rooms_path, notice: t("flash.rooms.destroyed")
    else
      redirect_to rooms_path, alert: @room.errors.full_messages.to_sentence
    end
  end

  private

  def room_params
    params.require(:room).permit(:code, :description, :capacity, :building)
  end
end
