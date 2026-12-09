require 'google/apis/calendar_v3'

class Sync::Calendar < Sync::Base
  EVENT_FIELDS = 'items(id,summary,htmlLink,status,start,recurringEventId),nextPageToken'

  def sync
    started_at = Time.current

    log("fetching events...")
    total = events.size
    log("#{total} events to sync")

    events.each_with_index do |event, index|
      next if event.status == "cancelled"
      next if event.recurring_event_id.present?
      next if event.id.blank?

      occurred_at = event_time(event)
      next if occurred_at.nil?

      register_action(event, occurred_at)

      log("#{index + 1}/#{total} processed") if (index + 1) % 100 == 0
    end

    user.update(calendar_synced_at: started_at)
    log("done, #{total} events processed")
  end

  protected

  # Une action par événement, rattachée à l'utilisateur. source_id (id Google)
  # rend le sync idempotent : relancer ne crée pas de doublon.
  def register_action(event, occurred_at)
    user.actions.find_or_create_by(kind: :calendar_event, source_id: event.id) do |action|
      action.title = event.summary.presence || "Événement"
      action.occurred_at = occurred_at
      action.url = event.html_link
    end
  end

  def event_time(event)
    (event.start&.date_time || event.start&.date)&.to_time
  end

  def events
    unless @events
      @events = []
      page_token = nil
      loop do
        response = calendar_service.list_events(
          'primary',
          single_events: true,
          order_by: 'startTime',
          max_results: 250,
          fields: EVENT_FIELDS,
          time_min: user.calendar_synced_at&.iso8601,
          page_token: page_token
        )
        @events.concat(response.items || [])
        page_token = response.next_page_token
        break if page_token.nil?
      end
    end
    @events
  end

  def calendar_service
    @calendar_service ||= build_service(Google::Apis::CalendarV3::CalendarService)
  end

  def scopes
    [ 'https://www.googleapis.com/auth/calendar.readonly' ]
  end
end
