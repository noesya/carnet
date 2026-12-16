class Actions::NotesController < ApplicationController
  before_action :set_action
  before_action :set_note, only: %i[edit update destroy]
  include EnsuresOwnNote # après set_note, ensure_own_note lit @note
  before_action :set_cycle, only: :create

  def create
    @note = @action.notes.new(note_params.merge(cycle: @cycle, user: current_user))
    if @note.save
      redirect_to edit_action_note_path(@action, @note)
    else
      redirect_to @action_day_path, alert: @note.errors.full_messages.to_sentence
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
    @action = Action.find(params.expect(:action_id))
    @day = @action.day
    @action_day_path = day_path(*@day.to_params)
  end

  def set_note
    @note = @action.notes.find(params.expect(:id))
  end

  def set_cycle
    @cycle = Cycle.find(params.expect(:cycle_id))
    redirect_to action_path(@action), alert: "Choisissez un cycle actif." if @cycle.nil?
  end

  # L'édition se fait depuis la page du jour, c'est le contexte de retour.
  def own_note_denied_target
    @action_day_path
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
