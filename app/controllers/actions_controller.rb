class ActionsController < ApplicationController
  before_action :set_action, only: %i[ show edit update destroy ]

  def index
    @actions = current_user.actions
                           .ordered
                           .includes(:user)
                           .page(params[:page])
    breadcrumb
  end

  def show
    @cycles = Cycle.ordered
    breadcrumb
    add_breadcrumb @action
  end

  def new
    @action = Action.new
    @action.occurred_at = DateTime.current
    breadcrumb
    add_breadcrumb "Nouvelle action"
  end

  def edit
    breadcrumb
    add_breadcrumb @action, @action
    add_breadcrumb "Modifier"
  end

  def create
    @action = Action.new(action_params)
    @action.user = current_user
    if @action.save
      redirect_to @action, notice: "Action was successfully created."
    else
      breadcrumb
      add_breadcrumb "Nouvelle action"
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @action.update(action_params)
      redirect_to @action, notice: "Action was successfully updated.", status: :see_other
    else
      add_breadcrumb @action, @action
      add_breadcrumb "Modifier"
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @action.destroy!
    redirect_to actions_path, notice: "Action was successfully destroyed.", status: :see_other
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_action
      @action = Action.find(params.expect(:id))
    end

    def breadcrumb
      super
      add_breadcrumb "Actions", actions_path
    end

    # Only allow a list of trusted parameters through.
    def action_params
      # "action" est réservé par Rails (params[:action] = nom de l'action du contrôleur).
      params.expect(action_record: [ :title, :description, :url, :occurred_at, :duration_in_hours, :kind ])
    end
end
