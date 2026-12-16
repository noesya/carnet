# == Schema Information
#
# Table name: actions
#
#  id                :uuid             not null, primary key
#  description       :text
#  duration_in_hours :integer          default(1), not null
#  is_research       :boolean          default(FALSE), not null
#  kind              :integer          default("call")
#  occurred_at       :datetime
#  title             :string
#  url               :string
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  source_id         :string
#  user_id           :uuid             not null
#
# Indexes
#
#  index_actions_on_user_id                         (user_id)
#  index_actions_on_user_id_and_kind_and_source_id  (user_id,kind,source_id) UNIQUE WHERE (source_id IS NOT NULL)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class Action < ApplicationRecord
  belongs_to :user
  has_many :notes, dependent: :destroy

  enum :kind, {
    call: 0,
    calendar_event: 1,
    email: 2,
    linkedin: 3,
    irl: 4,
    git_commit: 5,
    github_issue: 6,
    github_pull_request: 7
  }

  ICONS = {
    call: 'telephone-fill',
    calendar_event: 'calendar-event-fill',
    email: 'envelope-fill',
    linkedin: 'linkedin',
    irl: 'people-fill',
    git_commit: 'github',
    github_issue: 'github',
    github_pull_request: 'github'
  }

  validates :kind, :title, presence: true
  validates :occurred_at, presence: true
  validates :duration_in_hours, numericality: { only_integer: true, greater_than_or_equal_to: 1 }

  scope :ordered, -> { order(occurred_at: :desc) }
  scope :on_date, ->(date) { where(occurred_at: date.all_day) }
  scope :on_day, ->(day) { on_date(day.date) }
  scope :research, -> { where(is_research: true) }
  scope :during_year, -> (year) { 
    where(
      'actions.occurred_at >= ? AND actions.occurred_at <= ?',
      year.beginning_of_year,
      year.end_of_year
    )
  }
  scope :during_month, -> (month) {
    where(
      'actions.occurred_at >= ? AND actions.occurred_at <= ?',
      month.beginning_of_month,
      month.end_of_month
    )
  }
  def self.kind_options
    kinds.keys.map do |kind|
      label = I18n.t("activerecord.values.action.kind.#{kind}", default: kind.humanize)
      [ label, kind ]
    end
  end

  def self.years
    [2026]
  end

  def kind_label
    I18n.t(kind, scope: "activerecord.values.action.kind", default: kind.humanize)
  end

  def duration_label
    "#{duration_in_hours} h"
  end
  
  def day
    @day ||= Day.new(occurred_at.to_date)
  end

  def icon
    @icon ||= ICONS.fetch(kind.to_sym)
  end

  def to_s
    "#{title}"
  end
end
