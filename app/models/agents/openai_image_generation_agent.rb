# frozen_string_literal: true

module Agents
  class OpenaiImageGenerationAgent < Agent
    include OpenaiConcern

    can_dry_run!
    no_bulk_receive!
    default_schedule "never"

    DEFAULT_IMAGE_MODEL = "gpt-image-2.6-sunburst"

    description <<~MD
      The OpenAI Image Generation Agent generates images with GPT Image models and compatible services.

      It works with OpenAI and any service exposing a compatible `/v1/images/generations` endpoint.

      ### Configuration

      * `api_key` - Your API key (use `{% credential openai_api_key %}`). The instance key (`OPENAI_API_KEY`) is used only for requests to the origin of the instance base URL. For other providers that require authentication, set an agent key.
      * `base_url` - The API base URL. The instance base URL is set by `OPENAI_BASE_URL` and defaults to `https://api.openai.com/v1`.
      * `organization` - (Optional) OpenAI organization ID.
      * `model` - The model to use. Defaults to `#{DEFAULT_IMAGE_MODEL}`.
      * `prompt` - The text prompt describing the image to generate. Supports [Liquid](https://github.com/huginn/huginn/wiki/Formatting-Events-using-Liquid).
      * `n` - (Optional) Number of images to generate. The limit depends on the model.
      * `size` - Image dimensions supported by the model, such as `1024x1024` or `1536x1024`. GPT Image models also accept `auto`.
      * `quality` - Output quality supported by the model. For GPT Image, use `auto`, `low`, `medium`, or `high`.
      * `style` - (Optional, for compatible services using DALL-E models) `vivid` or `natural`. For GPT Image, describe the style in the prompt.
      * `response_format` - (Optional, for compatible services using legacy models) `url` or `b64_json`. GPT Image always returns base64 data.
      * `request_timeout` - (Optional) Timeout in seconds for API requests. Default: 60. Max: 600.
      * `output_mode` - (Optional) Set to `merge` to merge the original event payload into each emitted event. Default: `clean`.
      * `expected_receive_period_in_days` - How often you expect events to arrive.

      When `output_mode` is set to `merge`, each emitted event will contain the original incoming event's payload with the image generation fields merged on top.
    MD

    event_description <<~MD
      GPT Image emits one event per generated image:

          {
            "image_base64": "base64-encoded image data",
            "prompt": "The original prompt",
            "model": "#{DEFAULT_IMAGE_MODEL}",
            "size": "1024x1024",
            "index": 0
          }

      If the provider returns an image URL, the event has `image_url` instead of `image_base64`. `revised_prompt` contains the provider's revised prompt when available.

      Original event contents will be merged when `output_mode` is set to `merge`.
    MD

    def default_options
      {
        'api_key' => '{% credential openai_api_key %}',
        'base_url' => '',
        'organization' => '',
        'model' => DEFAULT_IMAGE_MODEL,
        'prompt' => '{{ prompt }}',
        'n' => '1',
        'size' => '1024x1024',
        'quality' => 'auto',
        'output_mode' => 'clean',
        'request_timeout' => '60',
        'expected_receive_period_in_days' => '1'
      }
    end

    def validate_options
      validate_openai_options!

      errors.add(:base, "model is required") unless options['model'].present?
      errors.add(:base, "prompt is required") unless options['prompt'].present?

      if options['n'].present? && options['n'].to_i <= 0
        errors.add(:base, "n must be a positive integer")
      end

      if options['size'].present? && !valid_image_size?(options['size'], options['model'])
        errors.add(:base, "size must be an image size supported by the model")
      end

      if options['response_format'].present? && !%w[url b64_json].include?(options['response_format'])
        errors.add(:base, "response_format must be 'url' or 'b64_json'")
      end
    end

    def receive(incoming_events)
      incoming_events.each do |event|
        interpolate_with(event) do
          perform_generation(event)
        end
      end
    end

    def check
      perform_generation
    end

    private

    def gpt_image_model?(model)
      model.to_s.start_with?('gpt-image-')
    end

    def valid_image_size?(size, model)
      if gpt_image_model?(model)
        size == 'auto' || /\A[1-9][0-9]*x[1-9][0-9]*\z/.match?(size.to_s)
      else
        %w[256x256 512x512 1024x1024 1792x1024 1024x1792].include?(size)
      end
    end

    def perform_generation(event = nil)
      opts = interpolated
      body = {
        'model' => opts['model'],
        'prompt' => opts['prompt']
      }

      body['n'] = opts['n'].to_i if opts['n'].present?
      body['size'] = opts['size'] if opts['size'].present?
      body['quality'] = opts['quality'] if opts['quality'].present?
      unless gpt_image_model?(body['model'])
        body['style'] = opts['style'] if opts['style'].present?
        body['response_format'] = opts['response_format'] if opts['response_format'].present?
      end

      response = openai_request(:post, 'images/generations', body)
      return unless response

      data = response['data']
      return error("No images returned from API") unless data&.any?

      base = openai_base_payload(event)

      data.each_with_index do |image, index|
        payload = {
          'prompt' => opts['prompt'],
          'revised_prompt' => image['revised_prompt'],
          'model' => opts['model'],
          'size' => opts['size'],
          'index' => index
        }

        if image['url']
          payload['image_url'] = image['url']
        elsif image['b64_json']
          payload['image_base64'] = image['b64_json']
        end

        create_event payload: base.merge(payload)
      end
    end
  end
end
