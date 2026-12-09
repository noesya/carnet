class ActionsController < ApplicationController
  before_action :set_action, only: %i[ show edit update destroy ]

  # GET /actions or /actions.json
  def index
    @actions = Action.sorted_by(params[:sort], params[:direction])
                     .includes(:user)
                     .page(params[:page])
  end

  # GET /actions/1 or /actions/1.json
  def show
  end

  # GET /actions/new
  def new
    @action = Action.new
    @action.occurred_at = DateTime.current
  end

  # GET /actions/1/edit
  def edit
  end

  # POST /actions or /actions.json
  def create
    @action = Action.new(action_params)
    @action.user = current_user

    respond_to do |format|
      if @action.save
        format.html { redirect_to @action, notice: "Action was successfully created." }
        format.json { render :show, status: :created, location: @action }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @action.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /actions/1 or /actions/1.json
  def update
    @action.user = current_user
    respond_to do |format|
      if @action.update(action_params)
        format.html { redirect_to @action, notice: "Action was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @action }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @action.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /actions/1 or /actions/1.json
  def destroy
    @action.destroy!

    respond_to do |format|
      format.html { redirect_to actions_path, notice: "Action was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_action
      @action = Action.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def action_params
      # "action" est réservé par Rails (params[:action] = nom de l'action du contrôleur).
      params.expect(action_record: [ :title, :description, :url, :occurred_at, :duration_in_hours, :kind ])
    end
end
