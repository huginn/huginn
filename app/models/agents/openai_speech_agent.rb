# frozen_string_literal: true

module Agents
  class OpenaiSpeechAgent < Agent
    include OpenaiConcern
    include FileHandling

    consumes_file_pointer!

    can_dry_run!
    no_bulk_receive!
    default_schedule "never"

    DEFAULT_TRANSCRIPTION_MODEL = "gpt-transcribe"

    description <<~MD
      The OpenAI Speech Agent provides **speech-to-text** and **text-to-speech** capabilities using an OpenAI-compatible API.

      It works with OpenAI, Azure OpenAI, and any other service exposing compatible `/v1/audio/transcriptions`, `/v1/audio/translations`, or `/v1/audio/speech` endpoints.

      ### Modes

      Set `mode` to one of:

      * `transcribe` - Convert audio to text using `/v1/audio/transcriptions`. Requires an audio file via `audio_url` or an incoming event with a `file_pointer`.
      * `translate` - Translate audio to English using the legacy `/v1/audio/translations` endpoint. Same input requirements as `transcribe`. OpenAI shuts down this endpoint on February 26, 2027.
      * `speak` - Convert text to audio using the TTS API (`/v1/audio/speech`). Requires `input_text`.

      ### Configuration

      * `api_key` - Your API key (use `{% credential openai_api_key %}`). The instance key (`OPENAI_API_KEY`) is used only for requests to the origin of the instance base URL. For other providers that require authentication, set an agent key.
      * `base_url` - The API base URL. The instance base URL is set by `OPENAI_BASE_URL` and defaults to `https://api.openai.com/v1`.
      * `organization` - (Optional) OpenAI organization ID.
      * `mode` - One of `transcribe`, `translate`, or `speak`.
      * `model` - The model to use. Defaults to `#{DEFAULT_TRANSCRIPTION_MODEL}` for transcription. Use `whisper-1` for the legacy translation endpoint or a speech model such as `tts-1` for TTS.
      * `audio_url` - (For transcribe/translate) URL of the audio file to process. Supports [Liquid](https://github.com/huginn/huginn/wiki/Formatting-Events-using-Liquid).
      * `input_text` - (For speak) The text to convert to speech. Supports Liquid.
      * `voice` - (For speak) The voice to use: `alloy`, `echo`, `fable`, `onyx`, `nova`, or `shimmer`.
      * `response_format` - (Optional) Use `json` with `#{DEFAULT_TRANSCRIPTION_MODEL}`. Legacy transcription and translation models can also support `text`, `srt`, `verbose_json`, or `vtt`. For TTS: `mp3`, `opus`, `aac`, `flac`, or `pcm`.
      * `language` - (Optional, transcribe only) ISO-639-1 language code to improve accuracy. The Agent sends it as a `languages` array for `#{DEFAULT_TRANSCRIPTION_MODEL}`.
      * `request_timeout` - (Optional) Timeout in seconds for API requests. Default: 60. Max: 600.
      * `output_mode` - (Optional) Set to `merge` to merge the original event payload into the emitted event. Default: `clean`.
      * `expected_receive_period_in_days` - How often you expect events to arrive.

      When `output_mode` is set to `merge`, the emitted event will contain the original incoming event's payload with the speech/transcription fields merged on top.
    MD

    event_description <<~MD
      **Transcribe/Translate mode** events look like:

          {
            "text": "The transcribed or translated text",
            "language": "en",
            "duration": 5.2,
            "full_response": { ... }
          }

      With `#{DEFAULT_TRANSCRIPTION_MODEL}`, `full_response` contains the detected `languages` list when available. The event sets `language` when the API identifies exactly one language and leaves `duration` empty.

      **Speak mode** events look like:

          {
            "audio_base64": "base64-encoded audio data",
            "content_type": "audio/mpeg",
            "model": "tts-1",
            "voice": "alloy",
            "input_text": "The original text"
          }

      Original event contents will be merged when `output_mode` is set to `merge`.
    MD

    def default_options
      {
        'api_key' => '{% credential openai_api_key %}',
        'base_url' => '',
        'organization' => '',
        'mode' => 'transcribe',
        'model' => DEFAULT_TRANSCRIPTION_MODEL,
        'audio_url' => '{{ audio_url }}',
        'input_text' => '{{ text }}',
        'voice' => 'alloy',
        'response_format' => 'json',
        'language' => '',
        'output_mode' => 'clean',
        'request_timeout' => '60',
        'expected_receive_period_in_days' => '1',
        'require_signed_file_pointer' => true
      }
    end

    TRANSCRIPTION_FORMATS = %w[json text srt verbose_json vtt].freeze
    TTS_FORMATS           = %w[mp3 opus aac flac pcm].freeze

    def validate_options
      validate_openai_options!

      errors.add(:base, "model is required") unless options['model'].present?

      mode = options['mode'].to_s
      unless %w[transcribe translate speak].include?(mode)
        errors.add(:base, "mode must be 'transcribe', 'translate', or 'speak'")
      end

      if options['response_format'].present? && !options['response_format'].to_s.include?('{{')
        fmt = options['response_format'].to_s
        case mode
        when 'transcribe'
          formats = transcription_formats(options['model'])
          unless formats.include?(fmt)
            errors.add(:base, "response_format for transcribe must be one of: #{formats.join(', ')}")
          end
        when 'translate'
          unless TRANSCRIPTION_FORMATS.include?(fmt)
            errors.add(:base, "response_format for #{mode} must be one of: #{TRANSCRIPTION_FORMATS.join(', ')}")
          end
        when 'speak'
          unless TTS_FORMATS.include?(fmt)
            errors.add(:base, "response_format for speak must be one of: #{TTS_FORMATS.join(', ')}")
          end
        end
      end

      if mode == 'speak'
        errors.add(:base, "input_text is required for speak mode") unless options['input_text'].present?
        errors.add(:base, "voice is required for speak mode") unless options['voice'].present?
      end
      validate_require_signed_file_pointer_options!
    end

    def receive(incoming_events)
      incoming_events.each do |event|
        interpolate_with(event) do
          case interpolated['mode']
          when 'transcribe'
            perform_transcription(event)
          when 'translate'
            perform_translation(event)
          when 'speak'
            perform_speech(event)
          end
        end
      end
    end

    def check
      case interpolated['mode']
      when 'transcribe'
        perform_transcription
      when 'translate'
        perform_translation
      when 'speak'
        perform_speech
      end
    end

    private

    def transcription_formats(model)
      model == DEFAULT_TRANSCRIPTION_MODEL ? ['json'] : TRANSCRIPTION_FORMATS
    end

    def perform_transcription(event = nil)
      opts = interpolated
      model = opts['model']
      fmt = opts['response_format'].presence || 'json'
      if model == DEFAULT_TRANSCRIPTION_MODEL && fmt != 'json'
        return error("response_format must be 'json' for #{model}")
      end

      audio_data = fetch_audio(event)
      return unless audio_data

      form_data = {
        'file' => audio_data,
        'model' => model,
        'response_format' => fmt
      }
      if (language_hint = opts['language'].presence)
        if model == DEFAULT_TRANSCRIPTION_MODEL
          form_data['languages'] = [language_hint]
        else
          form_data['language'] = language_hint
        end
      end

      response = openai_multipart_request('audio/transcriptions', form_data)
      return unless response

      if response.is_a?(Hash)
        language = response['language']
        if model == DEFAULT_TRANSCRIPTION_MODEL && response['languages']&.one?
          language = response.dig('languages', 0, 'code')
        end

        create_event payload: openai_base_payload(event).merge(
          'text' => response['text'],
          'language' => language,
          'duration' => response['duration'],
          'full_response' => response
        )
      else
        create_event payload: openai_base_payload(event).merge(
          fmt => response
        )
      end
    end

    def perform_translation(event = nil)
      audio_data = fetch_audio(event)
      return unless audio_data

      fmt = interpolated['response_format'].presence || 'json'

      form_data = {
        'file' => audio_data,
        'model' => interpolated['model']
      }
      form_data['response_format'] = fmt

      response = openai_multipart_request('audio/translations', form_data)
      return unless response

      if response.is_a?(Hash)
        create_event payload: openai_base_payload(event).merge(
          'text' => response['text'],
          'language' => 'en',
          'duration' => response['duration'],
          'full_response' => response
        )
      else
        create_event payload: openai_base_payload(event).merge(
          fmt => response
        )
      end
    end

    def perform_speech(event = nil)
      body = {
        'model' => interpolated['model'],
        'input' => interpolated['input_text'],
        'voice' => interpolated['voice']
      }
      body['response_format'] = interpolated['response_format'] if interpolated['response_format'].present?

      response = openai_raw_request(:post, 'audio/speech', body)
      return unless response

      content_type = response.headers['content-type'] || 'audio/mpeg'
      audio_base64 = Base64.strict_encode64(response.body)

      create_event payload: openai_base_payload(event).merge(
        'audio_base64' => audio_base64,
        'content_type' => content_type,
        'model' => interpolated['model'],
        'voice' => interpolated['voice'],
        'input_text' => interpolated['input_text']
      )
    end

    def fetch_audio(event = nil)
      if event && has_file_pointer?(event)
        io = get_io(event)
        filename = File.basename(event.payload.dig('file_pointer', 'file') || 'audio.wav')
        return Faraday::UploadIO.new(io, MIME::Types.type_for(filename).first&.content_type || 'audio/wav', filename)
      end

      audio_url = interpolated['audio_url']
      unless audio_url.present?
        error("No audio source provided. Set audio_url or send an event with a file_pointer.")
        return nil
      end

      response = openai_raw_connection.get(audio_url)
      unless response.success?
        error("Failed to fetch audio from #{audio_url}: HTTP #{response.status}")
        return nil
      end

      content_type = response.headers['content-type'] || 'audio/wav'
      extension = MIME::Types[content_type].first&.preferred_extension || 'wav'
      io = StringIO.new(response.body)
      Faraday::UploadIO.new(io, content_type, "audio.#{extension}")
    end
  end
end
