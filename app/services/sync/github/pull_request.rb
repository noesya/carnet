class Sync::Github::PullRequest
  attr_reader :data, :user

  def initialize(data, user)
    @data = data
    @user = user
  end

  def save_action!
    return unless action.new_record?
    action.occurred_at = occurred_at if action.new_record?
    action.title = title
    action.url = url
    action.description = description
    action.duration_in_hours = 1
    action.save!
  end

  private
 
  def action
    @action ||= user.actions.find_or_initialize_by(
      kind: :github_pull_request,
      source_id: source_id
    )
  end
  
  def title
    data.title
  end

  def url
    data.html_url
  end

  def description
    data.body
  end

  def source_id
    "github::pr:#{data.number}"
  end

  def occurred_at
    data.created_at
  end
end
