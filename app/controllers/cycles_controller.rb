class CyclesController < ApplicationController
  before_action :set_cycle, only: %i[ show edit update destroy ]

  def index
    @cycles = Cycle.ordered
    breadcrumb
  end

  def show
    @notes = @cycle.notes.ordered.page(params[:page])
    breadcrumb
    add_breadcrumb @cycle
  end

  def new
    @cycle = Cycle.new
    breadcrumb
    add_breadcrumb "Nouveau cycle"
  end

  def edit
    breadcrumb
    add_breadcrumb @cycle, @cycle
    add_breadcrumb "Modifier"
  end

  def create
    @cycle = Cycle.new(cycle_params)
    if @cycle.save
      redirect_to @cycle, notice: "Cycle was successfully created."
    else
      breadcrumb
      add_breadcrumb "Nouveau cycle"
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @cycle.update(cycle_params)
      redirect_to @cycle, notice: "Cycle was successfully updated.", status: :see_other
    else
      breadcrumb
      add_breadcrumb @cycle, @cycle
      add_breadcrumb "Modifier"
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @cycle.destroy!
    redirect_to cycles_path, notice: "Cycle was successfully destroyed.", status: :see_other
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_cycle
      @cycle = Cycle.find(params.expect(:id))
    end

    def breadcrumb
      super
      add_breadcrumb "Cycles", cycles_path
    end

    # Only allow a list of trusted parameters through.
    def cycle_params
      params.expect(cycle: [ :title, :description, :identifier, :active ])
    end
end
