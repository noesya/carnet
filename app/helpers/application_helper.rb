module ApplicationHelper
  def day_path_for(day)
    day_path(*day.to_params)
  end
end
