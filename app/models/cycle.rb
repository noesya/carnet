# == Schema Information
#
# Table name: cycles
#
#  id          :uuid             not null, primary key
#  active      :boolean
#  description :text
#  identifier  :string
#  title       :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
class Cycle < ApplicationRecord

  validates :title, :identifier, presence: true

  has_many :notes, dependent: :destroy

  def description_html
    markdown.render description
  end

  def to_s
    "#{title}"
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
