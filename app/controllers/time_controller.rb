class TimeController < ApplicationController
  before_action :setup
  
  def index
    @years = Action.years
  end

  def year
  end
  
  def month
  end

  def day
    @actions = current_user.actions
                           .on_day(@day)
                           .includes(notes: :cycle)
                           .ordered
                           .page(params[:page])
    @cycles = Cycle.where(active: true)
                   .order(:identifier, :title)
  end

  protected

  def setup
    breadcrumb
    add_breadcrumb "Feuilles de temps", time_path
    return unless params.has_key?(:year)
    @year = Date.new params[:year].to_i
    add_breadcrumb @year.year, year_path(@year.year)
    return unless params.has_key?(:month)
    @month = Date.new params[:year].to_i, params[:month].to_i
    add_breadcrumb l(@month, format: "%B").titleize, month_path(@year.year, @month.month)
    return unless params.has_key?(:day)
    @day = Day.from_params(year: params[:year], month: params[:month], day: params[:day])
    add_breadcrumb @day
  end
end
