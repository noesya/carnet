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
  DURATIONS = [
    1,
    2,
    4,
    8
  ]

  SORTABLE_COLUMNS = {
    "occurred_at" => "desc",
    "kind" => "asc",
    "title" => "asc",
    "duration_in_hours" => "desc"
  }.freeze

  belongs_to :user

  enum :kind, {
    call: 0,
    calendar_event: 1,
    email: 2,
    linkedin: 3,
    irl: 4,
    git_commit: 5
  }
  
  has_many :notes

  validates :kind, :title, presence: true
  validates :occurred_at, presence: true

  scope :ordered, -> { order(occurred_at: :desc) }

  def self.sorted_by(column, direction = nil)
    column = column.to_s
    column = "occurred_at" unless SORTABLE_COLUMNS.key?(column)

    direction = direction.to_s
    direction = SORTABLE_COLUMNS.fetch(column) unless %w[asc desc].include?(direction)

    order(arel_table[column].public_send(direction).nulls_last)
  end

  def kind_label
    I18n.t(kind, scope: "activerecord.values.action.kind", default: kind.humanize)
  end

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
