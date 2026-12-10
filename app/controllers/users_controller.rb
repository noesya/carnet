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

  def new
    @user = User.new
    breadcrumb
    add_breadcrumb "Nouvel utilisateurice"
  end

  def edit
    breadcrumb
    add_breadcrumb @user, @user
    add_breadcrumb "Modifier"
  end

  def create
    @user = User.new(user_params)

    if @user.save
      redirect_to @user, notice: "Utilisateurice créé avec succès."
    else
      breadcrumb
      add_breadcrumb "Nouvel utilisateurice"
      render :new, status: :unprocessable_entity
    end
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

  private
    def set_user
      @user = User.find(params.expect(:id))
    end

    def breadcrumb
      super
      add_breadcrumb "Utilisateurs", users_path
    end

    def user_params
      params.require(:user).permit(:first_name, :last_name, :github_token)
    end
end
