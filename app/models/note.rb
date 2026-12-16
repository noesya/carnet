# == Schema Information
#
# Table name: notes
#
#  id         :uuid             not null, primary key
#  text       :text
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  action_id  :uuid             not null
#  cycle_id   :uuid             not null
#  user_id    :uuid             not null
#
# Indexes
#
#  index_notes_on_action_id               (action_id)
#  index_notes_on_action_id_and_cycle_id  (action_id,cycle_id) UNIQUE
#  index_notes_on_cycle_id                (cycle_id)
#  index_notes_on_user_id                 (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (action_id => actions.id)
#  fk_rails_...  (cycle_id => cycles.id)
#  fk_rails_...  (user_id => users.id)
#
class Note < ApplicationRecord
  belongs_to :user
  belongs_to :action
  belongs_to :cycle

  after_save :mark_action_as_research

  validates :user, :action, :cycle, presence: true
  validate :cycle_must_be_active, on: :create
  validate :cycle_must_be_unique, on: :create

  scope :ordered, -> { order(created_at: :desc) }
  scope :during_year, -> (year) { 
    joins(:action).
    where(
      'actions.occurred_at >= ? AND actions.occurred_at <= ?',
      year.beginning_of_year,
      year.end_of_year
    )
  }
  scope :during_month, -> (month) {
    joins(:action).
    where(
      'actions.occurred_at >= ? AND actions.occurred_at <= ?',
      month.beginning_of_month,
      month.end_of_month
    )
  }

  def text_html
    markdown.render text.to_s
  end

  def short_id
    id.split('-').first
  end

  def to_s
    "Note #{short_id}"
  end

  protected

  def mark_action_as_research
    return unless text.present?
    action.update_column(:is_research, true)
  end

  def cycle_must_be_active
    return if cycle.nil? || cycle.active?

    errors.add(:cycle, "doit être actif")
  end

  def cycle_must_be_unique
    return if cycle.nil? || action.nil?

    errors.add(:cycle, "a déjà une note pour cette action") if action.notes.where(cycle_id: cycle.id).exists?
  end

  def markdown
    @markdown ||= markdown = Redcarpet::Markdown.new(
      Redcarpet::Render::HTML,
      autolink: true,
      tables: true
    )
  end

end
