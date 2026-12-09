class HomeController < ApplicationController
  def index
    @day = Day.previous_day_with_actions(current_user)
    @actions = current_user.actions.on_day(@day).includes(notes: :cycle).ordered
    @cycles = Cycle.active.ordered
  end
end
