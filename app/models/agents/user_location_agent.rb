require 'securerandom'

module Agents
  class UserLocationAgent < Agent
    cannot_be_scheduled!

    gem_dependency_check { defined?(Haversine) }

    description do
      <<~MD
        The User Location Agent creates events based on WebHook POSTS that contain a `latitude` and `longitude`.  You can use the [POSTLocation](https://github.com/cantino/post_location) or [PostGPS](https://github.com/chriseidhof/PostGPS) iOS app to post your location to `https://#{ENV['DOMAIN']}/users/#{user.id}/update_location/:secret` where `:secret` is specified in your options.

        #{'## Include `haversine` in your Gemfile to use this Agent!' if dependencies_missing?}

        If you want to only keep more precise locations, set `max_accuracy` to the upper bound, in meters. The default name for this field is `accuracy`, but you can change this by setting a value for `accuracy_field`.

        If you want to require a certain distance traveled, set `min_distance` to the minimum distance, in meters. Note that GPS readings and the measurement itself aren't exact, so don't rely on this for precision filtering.

        Both filters apply to incoming events and webhook requests.

        Locations are shown on an [OpenStreetMap](https://www.openstreetmap.org/) map.  To use Google Maps instead, set `api_key` to your [Google Maps JavaScript API key](https://developers.google.com/maps/documentation/javascript/get-api-key#key).
      MD
    end

    event_description <<~MD
      Assuming you're using the iOS application, events look like this:

          {
            "latitude": "37.12345",
            "longitude": "-122.12345",
            "timestamp": "123456789.0",
            "altitude": "22.0",
            "horizontal_accuracy": "5.0",
            "vertical_accuracy": "3.0",
            "speed": "0.52595",
            "course": "72.0703",
            "device_token": "..."
          }
    MD

    def working?
      event_created_within?(2) && !recent_error_logs?
    end

    def default_options
      {
        'secret' => SecureRandom.hex(7),
        'max_accuracy' => '',
        'min_distance' => '',
        'api_key' => '',
      }
    end

    def validate_options
      errors.add(:base,
                 "secret is required and must be longer than 4 characters") unless options['secret'].present? && options['secret'].length > 4
    end

    def receive(incoming_events)
      incoming_events.each do |event|
        interpolate_with(event) do
          handle_payload event.payload
        end
      end
    end

    def receive_web_request(params, method, _format)
      return ['Not Found', 404] unless method == 'post'
      return ['Not Authorized', 401] unless interpolated['secret'] == params['secret']

      handle_payload(params.except('secret'))
      ['ok', 200]
    end

    private

    def handle_payload(payload)
      location = Location.new(payload)
      return unless location.present?

      opts = interpolated
      accuracy = payload[opts['accuracy_field'].presence || 'accuracy']
      max_accuracy = opts['max_accuracy'].presence
      return if max_accuracy && accuracy && accuracy.to_i >= max_accuracy.to_i
      return unless far_enough?(location, opts['min_distance'].presence)

      if max_accuracy && accuracy.blank?
        log "Accuracy field missing; skipping accuracy filter"
      end

      create_event(payload:, location:)
      memory['last_location'] = payload
    end

    def far_enough?(location, min_distance)
      return true unless min_distance

      last_location = Location.new(memory['last_location'] || {})
      return true unless last_location.present?

      distance = Haversine.distance(last_location.lat, last_location.lng, location.lat, location.lng)
      distance.to_meters > min_distance.to_i
    end
  end
end
