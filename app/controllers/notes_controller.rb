class NotesController < ApplicationController
  before_action :set_note, only: %i[show edit update destroy]
  include EnsuresOwnNote # après set_note, ensure_own_note lit @note

  def index
    @notes = Note.includes(:action, :cycle, :user).ordered.page(params[:page])
    breadcrumb
  end

  def show
    breadcrumb
    add_breadcrumb @note
  end

  def new
    @note = Note.new
    breadcrumb
    add_breadcrumb "Nouvelle note"
  end


  def edit
    breadcrumb
    add_breadcrumb @note, @note
    add_breadcrumb "Modifier"
  end

  def create
    @note = Note.new(note_params.merge(user: current_user))

    if @note.save
      redirect_to @note, notice: "Note was successfully created."
    else
      add_breadcrumb "Nouvelle note"
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @note.update(note_params)
      redirect_to @note, notice: "Note was successfully updated.", status: :see_other
    else
      add_breadcrumb @note, @note
      add_breadcrumb "Modifier"
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @note.destroy!
    redirect_to notes_path, notice: "Note supprimée.", status: :see_other
  end

  private

  def set_note
    @note = Note.find(params.expect(:id))
  end

  def breadcrumb
    super
    add_breadcrumb "Notes", notes_path
  end

  def note_params
    params.require(:note).permit(:action_id, :cycle_id, :text)
  end
end
