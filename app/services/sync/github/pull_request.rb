class Sync::Github::PullRequest
  attr_reader :data, :user

  delegate :title, :body, :created_at, :html_url, :number, to: :data

  def initialize(data, user)
    @data = data
    @user = user
  end

  def source_id
    "github::pr:#{number}"
  end

  def url
    html_url
  end

  def description
    body
  end

  def occurred_at
    created_at
  end

  def save_action!
    return unless action.new_record?
    action.title = title
    action.occurred_at = occurred_at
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
end
