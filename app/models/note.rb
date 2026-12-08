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
#  index_notes_on_action_id  (action_id)
#  index_notes_on_cycle_id   (cycle_id)
#  index_notes_on_user_id    (user_id)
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

  validates :user, :action, :cycle, presence: true

  def text_html
    markdown.render text
  end

  def to_s
    "Note du #{created_at.strftime '%d/%m/%Y'}"
  end

  protected

  def markdown
    @markdown ||= markdown = Redcarpet::Markdown.new(
      Redcarpet::Render::HTML,
      autolink: true,
      tables: true
    )
  end

end
