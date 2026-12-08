# == Schema Information
#
# Table name: actions
#
#  id                :uuid             not null, primary key
#  description       :text
#  duration_in_hours :integer
#  kind              :integer          default("call")
#  occurred_at       :datetime
#  title             :string
#  url               :string
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  user_id           :uuid             not null
#
# Indexes
#
#  index_actions_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class Action < ApplicationRecord
  DURATIONS = [
    1,
    2,
    4,
    8
  ]
  belongs_to :user

  enum :kind, {
    call: 0,
    calendar_event: 1,
    email: 2,
    linkedin: 3,
    irl: 4,
    git_commit: 5
  }

  validates :kind, :title, presence: true
  validates :occurred_at, presence: true

  scope :ordered, -> { order(occurred_at: :desc) }

  def self.kind_options
    kinds.keys.map do |kind|
      label = I18n.t("activerecord.values.action.kind.#{kind}", default: kind.humanize)
      [ label, kind ]
    end
  end

  def self.duration_options
    DURATIONS.map do |duration|
      label = I18n.t("activerecord.values.action.duration_in_hours.#{duration}")
      [ label, duration ]
    end
  end

  def to_s
    "#{title}"
  end
end
