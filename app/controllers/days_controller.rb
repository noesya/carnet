class DaysController < ApplicationController
  def show
    @day = Day.from_params(
      year: params[:year],
      month: params[:month],
      day: params[:day]
    )
    @actions = current_user.actions
                           .on_day(@day)
                           .includes(notes: :cycle)
                           .ordered
                           .page(params[:page])
    @cycles = Cycle.where(active: true).order(:identifier, :title)
    breadcrumb
    add_breadcrumb @day
  end
end
