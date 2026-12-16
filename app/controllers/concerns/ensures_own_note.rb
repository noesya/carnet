module EnsuresOwnNote
  extend ActiveSupport::Concern

  included do
    before_action :ensure_own_note, only: %i[edit update destroy]
  end

  private

  # La lecture est ouverte à tous ; l'écriture est réservée à l'auteurice de la note.
  # À inclure après le before_action qui pose @note.
  def ensure_own_note
    return if @note.user == current_user
    redirect_to own_note_denied_target, alert: "Vous ne pouvez modifier que vos propres notes."
  end

  def own_note_denied_target
    @note
  end
end
