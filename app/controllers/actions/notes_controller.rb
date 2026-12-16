class Actions::NotesController < ApplicationController
  before_action :set_action
  before_action :set_note, only: %i[edit update destroy]
  before_action :set_cycle, only: %i[new create]

  def new
    @note = @action.notes.new(cycle: @cycle, user: current_user)
    breadcrumb
    add_breadcrumb "Nouvelle note"
  end

  def create
    params = note_params.merge(cycle: @cycle, user: current_user)
    @note = @action.notes.new(params)
    if @note.save
      redirect_to edit_action_note_path(@action, @note)
    else
      breadcrumb
      add_breadcrumb "Nouvelle note"
      render :new, status: :unprocessable_content
    end
  end

  def edit
    @cycle = @note.cycle
    breadcrumb
    add_breadcrumb @note
  end

  def update
    if @note.update(note_params)
      id = "#action-#{@note.action.id}"
      redirect_to @action_day_path + id, notice: "Note mise à jour.", status: :see_other
    else
      @cycle = @note.cycle
      breadcrumb
      add_breadcrumb @note
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @note.destroy!
    redirect_to action_path(@action), notice: "Note supprimée.", status: :see_other
  end

  private

  def set_action
    @action = current_user.actions.find(params.expect(:action_id))
    @day = @action.day
    @action_day_path = day_path(*@day.to_params)
  end

  def set_note
    @note = @action.notes.find(params.expect(:id))
  end

  def set_cycle
    @cycle = Cycle.where(active: true).find_by(id: params[:cycle_id])
    redirect_to action_path(@action), alert: "Choisissez un cycle actif." if @cycle.nil?
  end

  def breadcrumb
    super
    add_breadcrumb "Actions", actions_path
    add_breadcrumb @action, action_path(@action)
  end

  def note_params
    params.fetch(:note, {}).permit(:text)
  end
end
