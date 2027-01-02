require 'rails_helper'

describe Agents::MailKiteAgent do
  before do
    @valid_options = {
      'api_key' => 'mk_test_secret',
      'from' => 'notifications@example.com',
      'recipients' => 'bob@example.com',
      'subject' => "{{ subject | default: 'You have a notification!' }}",
      'body' => '{{ message | default: text | default: body }}',
      'content_type' => 'text/plain',
      'expected_receive_period_in_days' => '2'
    }

    @checker = Agents::MailKiteAgent.new(name: 'MailKite Agent', options: @valid_options)
    @checker.user = users(:bob)
    @checker.save!

    @event = Event.new
    @event.agent = agents(:bob_weather_agent)
    @event.payload = {
      'subject' => 'Weather alert',
      'message' => 'Looks like it is going to rain'
    }
    @event.save!

    stub_request(:post, 'https://api.mailkite.dev/v1/send')
      .to_return(
        status: 200,
        body: { id: 'msg_123', status: 'queued' }.to_json,
        headers: { 'Content-Type' => 'application/json' }
      )
  end

  def event_with_payload(payload)
    event = Event.new
    event.agent = agents(:bob_weather_agent)
    event.payload = payload
    event.save!
    event
  end

  describe 'validation' do
    it 'is valid with the required options' do
      expect(@checker).to be_valid
    end

    it 'requires api_key' do
      @checker.options['api_key'] = ''
      expect(@checker).not_to be_valid
    end

    it 'requires from' do
      @checker.options['from'] = ''
      expect(@checker).not_to be_valid
    end

    it 'requires subject' do
      @checker.options['subject'] = ''
      expect(@checker).not_to be_valid
    end

    it 'requires expected_receive_period_in_days' do
      @checker.options['expected_receive_period_in_days'] = ''
      expect(@checker).not_to be_valid
    end

    it 'accepts blank or valid content types' do
      @checker.options['content_type'] = ''
      expect(@checker).to be_valid

      @checker.options['content_type'] = 'text/plain'
      expect(@checker).to be_valid

      @checker.options['content_type'] = 'text/html'
      expect(@checker).to be_valid

      @checker.options['content_type'] = 'text/markdown'
      expect(@checker).not_to be_valid
    end

    it 'validates recipients when provided' do
      @checker.options['recipients'] = ''
      expect(@checker).to be_valid

      @checker.options['recipients'] = 'bob@example.com'
      expect(@checker).to be_valid

      @checker.options['recipients'] = ['bob@example.com', 'jane@example.com']
      expect(@checker).to be_valid

      @checker.options['recipients'] = '{{ email }}'
      expect(@checker).to be_valid

      @checker.options['recipients'] = 'not-an-email'
      expect(@checker).not_to be_valid
    end
  end

  describe '#recipients' do
    it "defaults to the user's email address" do
      @checker.options['recipients'] = ''
      expect(@checker.recipients).to eq(['bob@example.com'])
    end

    it 'wraps a string and keeps an array' do
      @checker.options['recipients'] = 'jane@example.com'
      expect(@checker.recipients).to eq(['jane@example.com'])

      @checker.options['recipients'] = ['bob@example.com', 'jane@example.com']
      expect(@checker.recipients).to eq(['bob@example.com', 'jane@example.com'])
    end

    it 'interpolates' do
      @checker.options['recipients'] = '{{ username }}@example.com'
      expect(@checker.recipients('username' => 'jane')).to eq(['jane@example.com'])
    end
  end

  describe '#receive' do
    it 'posts a JSON email request with Bearer auth and logs the response' do
      @checker.receive([@event])

      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with(
          headers: {
            'Authorization' => 'Bearer mk_test_secret',
            'Content-Type' => 'application/json',
            'Accept' => 'application/json'
          },
          body: {
            from: 'notifications@example.com',
            to: ['bob@example.com'],
            subject: 'Weather alert',
            text: 'Looks like it is going to rain'
          }.to_json
        )
      expect(@checker.logs.first.message).to include('msg_123', 'queued', 'bob@example.com')
      expect(@checker.logs.map(&:message).join("\n")).not_to include('mk_test_secret')
    end

    it 'uses the default subject and body fallback when event fields are missing' do
      event = event_with_payload('data' => 'Something you should know about')
      @checker.receive([event])

      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with { |request|
          body = JSON.parse(request.body)
          body['subject'] == 'You have a notification!' &&
            body['text'] == "Event\n  data: Something you should know about"
        }
    end

    it 'sends one request per event with interpolated content' do
      event2 = event_with_payload('subject' => 'Second', 'message' => 'Another message')
      @checker.receive([@event, event2])

      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send').twice
      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with { |request| JSON.parse(request.body)['subject'] == 'Second' }
      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with { |request| JSON.parse(request.body)['text'] == 'Another message' }
    end

    it 'supports multiple recipients' do
      @checker.options['recipients'] = ['bob@example.com', 'jane@example.com']
      @checker.receive([@event])

      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with { |request| JSON.parse(request.body)['to'] == ['bob@example.com', 'jane@example.com'] }
    end

    it 'defaults to the account email address when recipients is blank' do
      @checker.options.delete('recipients')
      @checker.receive([@event])

      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with { |request| JSON.parse(request.body)['to'] == ['bob@example.com'] }
    end

    it 'supports liquid templates in recipients' do
      @checker.options['recipients'] = '{{ username }}@example.com'
      event = event_with_payload('username' => 'jane', 'message' => 'Hello')
      @checker.receive([event])

      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with { |request| JSON.parse(request.body)['to'] == ['jane@example.com'] }
    end

    it 'supports credentials for the API key without exposing the key in logs' do
      users(:bob).user_credentials.create!(credential_name: 'mailkite_api_key', credential_value: 'mk_from_credential')
      @checker.options['api_key'] = '{% credential mailkite_api_key %}'
      @checker.receive([@event])

      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with(headers: { 'Authorization' => 'Bearer mk_from_credential' })
      expect(@checker.logs.map(&:message).join("\n")).not_to include('mk_from_credential')
    end

    it 'sends body as HTML when content_type is text/html' do
      @checker.options['content_type'] = 'text/html'
      @checker.options['body'] = '<p>{{ message }}</p>'
      @checker.receive([@event])

      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with { |request|
          body = JSON.parse(request.body)
          body['html'] == '<p>Looks like it is going to rain</p>' && !body.key?('text')
        }
    end

    it 'supports separate text and html templates' do
      @checker.options['text'] = 'Plain: {{ message }}'
      @checker.options['html'] = '<p>HTML: {{ message }}</p>'
      @checker.receive([@event])

      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with { |request|
          body = JSON.parse(request.body)
          body['text'] == 'Plain: Looks like it is going to rain' &&
            body['html'] == '<p>HTML: Looks like it is going to rain</p>'
        }
    end

    it 'sends body as HTML when the html option is true' do
      @checker.options['html'] = true
      @checker.options['body'] = '<p>{{ message }}</p>'
      @checker.receive([@event])

      expect(WebMock).to have_requested(:post, 'https://api.mailkite.dev/v1/send')
        .with { |request|
          body = JSON.parse(request.body)
          body['html'] == '<p>Looks like it is going to rain</p>' && !body.key?('text')
        }
    end

    it 'logs non-2xx errors and does not leak the API key' do
      stub_request(:post, 'https://api.mailkite.dev/v1/send')
        .to_return(
          status: 422,
          body: { error: { message: 'The from address is not on a verified domain' } }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )

      expect {
        @checker.receive([@event])
      }.not_to raise_error

      message = @checker.logs.first.message
      expect(message).to include('MailKite API error (HTTP 422)', 'verified domain')
      expect(@checker.logs.map(&:message).join("\n")).not_to include('mk_test_secret')
    end

    it 'logs plain-text error responses' do
      stub_request(:post, 'https://api.mailkite.dev/v1/send')
        .to_return(status: 502, body: 'Bad Gateway')

      @checker.receive([@event])

      expect(@checker.logs.first.message).to include('MailKite API error (HTTP 502)', 'Bad Gateway')
    end

    it 'logs network errors without raising' do
      stub_request(:post, 'https://api.mailkite.dev/v1/send')
        .to_raise(Net::ReadTimeout.new('execution expired'))

      expect {
        @checker.receive([@event])
      }.not_to raise_error

      message = @checker.logs.first.message
      expect(message).to include('Error sending email via MailKite', 'Net::ReadTimeout')
      expect(@checker.logs.map(&:message).join("\n")).not_to include('mk_test_secret')
    end

    it 'logs an error when the API key renders blank' do
      @checker.options['api_key'] = '{{ missing_key }}'
      expect {
        @checker.receive([event_with_payload('message' => 'Hello')])
      }.not_to raise_error

      expect(@checker.logs.first.message).to include('api_key is required')
      expect(WebMock).not_to have_requested(:post, 'https://api.mailkite.dev/v1/send')
    end

    it 'does not send a request during a dry run' do
      result = @checker.dry_run!(@event)

      expect(WebMock).not_to have_requested(:post, 'https://api.mailkite.dev/v1/send')
      expect(result[:log]).to include('Dry run: would send email via MailKite')
      expect(result[:log]).not_to include('mk_test_secret')
    end
  end

  describe '#working?' do
    it 'checks whether events were received within the expected period' do
      expect(@checker).not_to be_working

      @checker.update!(last_receive_at: Time.now)
      expect(@checker).to be_working

      travel_to(3.days.from_now) do
        expect(@checker.reload).not_to be_working
      end
    end
  end

  describe 'agent behavior flags' do
    it 'is registered as an agent type' do
      expect(Agent.valid_type?('Agents::MailKiteAgent')).to be(true)
    end

    it 'can dry run and cannot be scheduled, create events, or bulk receive' do
      expect(@checker.can_dry_run?).to be_truthy
      expect(@checker.cannot_be_scheduled?).to be_truthy
      expect(@checker.cannot_create_events?).to be_truthy
      expect(@checker.no_bulk_receive?).to be_truthy
    end
  end
end
