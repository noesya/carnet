class UsersController < ApplicationController
  def index
    @users = User.ordered
  end

  def show
    @user = User.find(params.expect(:id))
  end
end
