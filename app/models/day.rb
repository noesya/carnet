class Day
  class InvalidDate < StandardError; end

  attr_reader :date

  class << self
    def from_params(year:, month:, day:)
      new(Date.new(year.to_i, month.to_i, day.to_i))
    rescue Date::Error
      raise InvalidDate
    end

    def today
      new(Date.current)
    end

    def yesterday
      new(Date.yesterday)
    end

    # Journée la plus récente avant aujourd'hui contenant des actions :
    # le lundi, on remonte ainsi au vendredi plutôt que de s'arrêter sur le dimanche vide.
    def previous_day_with_actions(user)
      last_occurred_at = user.actions
                             .where(occurred_at: ...Date.current.beginning_of_day)
                             .maximum(:occurred_at)

      last_occurred_at ? new(last_occurred_at.to_date) : yesterday
    end
  end

  def initialize(date)
    @date = date
    freeze
  end

  def previous
    Day.new(date.prev_day)
  end

  def next_day
    Day.new(date.next_day)
  end

  def today?
    date == Date.current
  end

  def yesterday?
    date == Date.yesterday
  end

  def weekend?
    date.saturday? || date.sunday?
  end

  def to_s
    I18n.l(date, format: "%A %e %B %Y")
  end

  def iso8601
    date.iso8601
  end

  def to_params
    [ date.year, date.month, date.day ]
  end

  def ==(other)
    other.is_a?(Day) && date == other.date
  end
  alias eql? ==

  def hash
    date.hash
  end
end
