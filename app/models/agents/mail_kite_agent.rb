module Agents
  class MailKiteAgent < Agent
    include EmailConcern

    API_URL = 'https://api.mailkite.dev/v1/send'.freeze
    CONTENT_TYPES = %w[text/plain text/html].freeze

    class DeliveryError < StandardError; end

    can_dry_run!
    cannot_be_scheduled!
    cannot_create_events!
    no_bulk_receive!

    description <<~MD
      The MailKite Agent sends any events it receives as email through [MailKite](https://mailkite.dev).

      MailKite is a transactional email service with a single JSON API and a verified sending domain, so no SMTP
      configuration or provider SDK is needed.  Create an API key in your MailKite account and verify the domain
      you want to send from.

      Options:

      * `api_key` - required.  Your MailKite API key.  You can also store it as a Huginn credential and use
        `{% credential mailkite_api_key %}`.
      * `from` - required.  The sender address, which must be on a domain verified in MailKite.  Supports
        [Liquid](https://github.com/huginn/huginn/wiki/Formatting-Events-using-Liquid) templating.
      * `recipients` - optional.  One email address or an array of addresses.  Defaults to your Huginn account's
        email address when left blank.  Supports Liquid templating.
      * `subject` - required.  The email subject line, with Liquid templating.  The default is
        `{{ subject | default: 'You have a notification!' }}`.
      * `body` - the main message body, with Liquid templating.  The default is
        `{{ message | default: text | default: body }}`; if that is blank, a listing of the incoming event's
        payload is used.
      * `text` - optional.  A plain-text body template.  When `content_type` is not `text/html`, `body` is used
        as the plain-text body unless `text` is provided.
      * `html` - optional.  An HTML body template, or `true` to send `body` as HTML.  When `content_type` is
        `text/html`, `body` is used as the HTML body unless `html` is provided.
      * `content_type` - optional.  Either `text/plain` (the default) or `text/html`.  Controls whether `body`
        is sent as the `text` or `html` body.
      * `expected_receive_period_in_days` - required.  The maximum number of days you expect to pass between
        events being received by this agent.

      Successful responses include the MailKite message `id` and `status`, which are written to the agent log.
      API and network errors are recorded in the agent log without exposing your API key.
    MD

    def default_options
      {
        'api_key' => '',
        'from' => '',
        'recipients' => '',
        'subject' => "{{ subject | default: 'You have a notification!' }}",
        'body' => '{{ message | default: text | default: body }}',
        'text' => '',
        'html' => '',
        'content_type' => 'text/plain',
        'expected_receive_period_in_days' => '2'
      }
    end

    def validate_options
      errors.add(:base, "api_key is required") if options['api_key'].blank?
      errors.add(:base, "from is required") if options['from'].blank?

      content_type = options['content_type'].to_s
      if content_type.present? && !content_type.include?('{') && !CONTENT_TYPES.include?(content_type)
        errors.add(:base, "content_type must be 'text/plain' or 'text/html'")
      end
    end

    def receive(incoming_events)
      incoming_events.each do |event|
        interpolate_with(event) do
          send_email(event)
        end
      end
    end

    private

    def send_email(event)
      request = build_request(event)

      if dry_run?
        log "Dry run: would send email via MailKite to #{request[:payload]['to'].join(', ')} with event #{event.id}"
        return
      end

      response = post_to_mailkite(request)
      handle_response(response, event, request[:payload]['to'])
    rescue DeliveryError => e
      error("Error sending email via MailKite for event #{event.id}: #{e.message}")
    rescue StandardError => e
      error("Error sending email via MailKite for event #{event.id}: #{e.class}: #{e.message}")
    end

    def build_request(event)
      api_key = interpolated['api_key'].to_s
      from = interpolated['from'].to_s
      raise DeliveryError, "api_key is required" if api_key.blank?
      raise DeliveryError, "from is required" if from.blank?

      to = recipients
      raise DeliveryError, "recipients must include at least one email address" if to.blank?

      content_type = interpolated['content_type'].to_s.strip
      content_type = 'text/plain' if content_type.blank?
      unless CONTENT_TYPES.include?(content_type)
        raise DeliveryError, "content_type must be 'text/plain' or 'text/html'"
      end

      body = interpolated['body'].to_s
      body = fallback_body(event) if body.blank?

      text_option = interpolated['text'].to_s
      html_option = interpolated['html']
      html_flag = boolify(html_option) == true
      html_template = html_option.is_a?(String) && boolify(html_option).nil? ? html_option : nil

      if html_flag || content_type == 'text/html'
        text_body = text_option.presence
        html_body = html_template.presence || body
      else
        text_body = text_option.presence || body
        html_body = html_template.presence
      end

      payload = {
        'from' => from,
        'to' => to
      }
      subject = interpolated['subject'].to_s
      payload['subject'] = subject if subject.present?
      payload['text'] = text_body if text_body.present?
      payload['html'] = html_body if html_body.present?

      { api_key: api_key, payload: payload }
    end

    def fallback_body(event)
      presentation = present(event.payload)
      [presentation[:title], *presentation[:entries].map { |entry| "  #{entry}" }].compact.join("\n")
    end

    def post_to_mailkite(request)
      HTTParty.post(
        API_URL,
        headers: {
          'Authorization' => "Bearer #{request[:api_key]}",
          'Content-Type' => 'application/json',
          'Accept' => 'application/json'
        },
        body: JSON.generate(request[:payload]),
        open_timeout: NetworkTimeout.open_timeout,
        timeout: NetworkTimeout.timeout
      )
    end

    def handle_response(response, event, recipients)
      unless (200..299).cover?(response.code.to_i)
        raise DeliveryError, "MailKite API error (HTTP #{response.code}): #{response_error_message(response)}"
      end

      data = parse_json(response.body)
      id = data['id'] if data.is_a?(Hash)
      status = data['status'] if data.is_a?(Hash)
      details = [("id: #{id}" if id.present?), ("status: #{status}" if status.present?)].compact.join(', ')
      suffix = details.present? ? " (#{details})" : ''
      log "Sent email via MailKite to #{recipients.join(', ')} with event #{event.id}#{suffix}"
    end

    def response_error_message(response)
      data = parse_json(response.body)
      message =
        case data
        when Hash
          error = data['error'] || data['message'] || data['errors']
          case error
          when Hash
            error['message'] || error.to_json
          when Array
            error.map { |item| item.is_a?(Hash) ? (item['message'] || item.to_json) : item.to_s }.join(', ')
          else
            error.to_s
          end
        when String
          data
        end

      message = response.body.to_s if message.blank?
      message = response.message.to_s if message.blank?
      message = 'unknown error' if message.blank?
      message.truncate(500)
    end

    def parse_json(body)
      JSON.parse(body.to_s)
    rescue JSON::ParserError
      nil
    end
  end
end
