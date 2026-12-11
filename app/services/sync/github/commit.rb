class Sync::Github::Commit
  attr_reader :data, :repo, :user

  def initialize(data, repo, user)
    @data = data
    @repo = repo
    @user = user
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
      kind: :git_commit,
      source_id: source_id
    )
  end

  def title
    message.lines.first.to_s.strip
  end

  def occurred_at
    data.commit.author.date
  end

  def url
    data.html_url
  end

  def source_id
    "github::commit:#{sha}"
  end

  def description
    body = message.lines[1..].join.strip
    "(dans #{repo.full_name})\n\n#{body}"
  end

  # Le champ message de haut niveau peut être absent (merge commits, etc.) ;
  # l'objet imbriqué commit.message fait alors référence.
  def message
    @message ||= data.message.presence || data.commit&.message.to_s
  end

  def sha
    @sha ||= data.sha
  end
end
