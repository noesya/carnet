class UsersController < ApplicationController
  before_action :set_user, only: %i[ show edit update destroy ]

  def index
    @users = User.ordered
    breadcrumb
  end

  def show
    breadcrumb
    add_breadcrumb @user
  end

  def edit
    breadcrumb
    add_breadcrumb @user, @user
    add_breadcrumb "Modifier"
  end

  def update
    if @user.update(user_params)
      redirect_to @user, notice: "Utilisateurice mis à jour avec succès."
    else
      add_breadcrumb @user, @user
      add_breadcrumb "Modifier"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy!
    redirect_to users_url, notice: "Utilisateurice supprimé avec succès."
  end

  def update_github_token
    if current_user.update(user_params)
      redirect_to current_user, notice: "Token GitHub enregistré. La synchronisation commencera bientôt."
    else
      redirect_to current_user, alert: "Impossible d'enregistrer le token GitHub."
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_user
      @user = User.find(params[:id])
    end

    def breadcrumb
      super
      add_breadcrumb "Utilisateurs", users_path
    end

    # Only allow a list of trusted parameters through.
    def user_params
      params.require(:user).permit(:github_token)
    end
end
