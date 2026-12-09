class ApplicationController < ActionController::Base
  include WithErrors
  
  before_action :authenticate_user!

  protected

  def breadcrumb
    add_breadcrumb "Accueil", root_path
  end
end
