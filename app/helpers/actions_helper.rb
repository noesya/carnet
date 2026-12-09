module ActionsHelper
  def sort_link(label, column)
    column = column.to_s
    current = sort_column == column
    direction = current ? (sort_direction == "asc" ? "desc" : "asc") : Action::SORTABLE_COLUMNS.fetch(column)
    arrow = current ? (sort_direction == "asc" ? "↑" : "↓") : nil

    link_to actions_path(sort: column, direction: direction), class: "text-reset text-decoration-none" do
      safe_join([ label, arrow && tag.span(arrow, class: "ms-1 text-muted") ].compact)
    end
  end

  def aria_sort(column)
    return "none" unless sort_column == column.to_s

    sort_direction == "asc" ? "ascending" : "descending"
  end

  def sort_column
    column = params[:sort].to_s
    Action::SORTABLE_COLUMNS.key?(column) ? column : "occurred_at"
  end

  def sort_direction
    direction = params[:direction].to_s
    %w[asc desc].include?(direction) ? direction : Action::SORTABLE_COLUMNS.fetch(sort_column)
  end
end
