require 'google/apis/calendar_v3'

class Sync::Calendar < Sync::Base
  EVENT_FIELDS = 'items(id,summary,description,htmlLink,status,start,end,attendees,recurringEventId),nextPageToken'

  def sync
    started_at = Time.current

    log("fetching events...")
    total = events.size
    log("#{total} events to sync")

    events.each_with_index do |event, index|
      next if event.status == "cancelled"
      # La série récurrente elle-même n'est pas une occurrence ; ses
      # occurrences passées, qui ont un id unique, sont importées.
      next if event.recurring_event_id == event.id
      next if event.id.blank?

      occurred_at = event_time(event)
      next if occurred_at.nil?

      register_action(event, occurred_at)

      log("#{index + 1}/#{total} processed") if (index + 1) % 100 == 0
    end

    user.update_columns(calendar_synced_at: started_at)
    log("done, #{total} events processed")
  end

  protected

  # Une action par événement, rattachée à l'utilisateur.
  # source_id (id Google) rend le sync idempotent : relancer ne crée pas de doublon.
  def register_action(event, occurred_at)
    action = user.actions.find_or_initialize_by(kind: :calendar_event, source_id: event.id)

    if action.new_record?
      action.title = event.summary.presence || "Événement"
      action.description = event_description(event)
      action.occurred_at = occurred_at
      action.url = event.html_link
      action.duration_in_hours = event_duration_in_hours(event)
    end

    action.save!
  end

  # Liste des participants et participantes, puis la description saisie dans
  # l'événement Google.
  def event_description(event)
    sections = []
    names = attendee_names(event)

    if names.any?
      sections << [ "Participants et participantes :", *names.map { |name| "- #{name}" } ].join("\n")
    end
    sections << event.description.strip if event.description.present?

    sections.join("\n\n").presence
  end

  # Les salles et le propriétaire du calendrier ne sont pas des participants.
  def attendee_names(event)
    (event.attendees || [])
      .reject { |attendee| attendee.resource || attendee.email == user.email }
      .map { |attendee| attendee.display_name.presence || attendee.email }
      .compact
      .uniq
  end

  def event_time(event)
    (event.start&.date_time || event.start&.date)&.to_time
  end

  def event_end_time(event)
    (event.end&.date_time || event.end&.date)&.to_time
  end

  # Durée de l'événement en heures, arrondie au supérieur, avec un minimum
  # d'une heure. Un événement sur la journée entière compte 8 h par jour.
  def event_duration_in_hours(event)
    starts_at = event_time(event)
    ends_at = event_end_time(event)
    return 1 if starts_at.nil? || ends_at.nil?

    if all_day?(event)
      [ (ends_at.to_date - starts_at.to_date).to_i * 8, 1 ].max
    else
      [ ((ends_at - starts_at) / 1.hour).ceil, 1 ].max
    end
  end

  def all_day?(event)
    event.start&.date_time.nil? && event.start&.date.present?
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
          time_max: Time.current.utc.iso8601,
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

  def build_service(service_class)
    service = service_class.new
    service.authorization = authorization
    service
  end

  def authorization
    unless @authorization
      @authorization = Google::Auth::ServiceAccountCredentials.make_creds(
        json_key_io: StringIO.new(json_key),
        scope: scopes
      )
      @authorization.sub = user.email
      @authorization.fetch_access_token!
    end
    @authorization
  end

  def json_key
    @json_key ||= Base64.decode64(ENV.fetch('GOOGLE_APPLICATION_CREDENTIALS_BASE64'))
  end

  def internal?(email)
    email.end_with?("@#{organization_domain}")
  end

  def organization_domain
    user.email.split('@').last
  end
end
