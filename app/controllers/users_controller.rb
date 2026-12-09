class UsersController < ApplicationController
  def index
    @users = User.ordered
    breadcrumb
  end

  def show
    @user = User.find(params.expect(:id))
    breadcrumb
    add_breadcrumb @user
  end

  protected

  def breadcrumb
    super
    add_breadcrumb "Utilisateurices", users_path
  end
end
