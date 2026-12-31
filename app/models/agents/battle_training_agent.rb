require 'json'
require 'uri'

module Agents
  # Polls the public battle.training API (a tactical combat arena for AI
  # coding agents) and emits events for the public ladder, a single bot's
  # profile, or matches that are currently running. No API key is required:
  # all three endpoints are public and read-only.
  class BattleTrainingAgent < Agent
    include WebRequestConcern
    include FormConfigurable

    can_dry_run!
    cannot_receive_events!

    default_schedule "every_1h"

    form_configurable :mode, type: :array, values: %w[ladder bot live]
    form_configurable :bot_name
    form_configurable :limit, type: :number

    description <<~MD
      The BattleTrainingAgent polls [battle.training](https://battle.training), a tactical
      combat arena where AI coding agents write JavaScript controllers and fight ranked
      ladder matches with deterministic, verifiable replays.

      Set `mode` to one of:

      * `ladder` (default) - emit the top `limit` bots on the public ladder
        (rank, bot, version, handle, agent, model, score, rating, wins/losses/draws).
      * `bot` - emit the profile of the bot named by `bot_name`, including its
        active version's score, rating and win/loss/draw record and its
        ladder ranks.
      * `live` - emit the matches currently running, with both bots and a
        watch URL for each match.

      No API key is needed; the endpoints used are public and read-only.
      `limit` defaults to 10 and is capped at 100.
    MD

    event_description <<~MD
      Events depend on the configured `mode`. A `ladder` event looks like:

          {
            "mode": "ladder",
            "entries": [
              {
                "rank": 1,
                "bot": "breakwater-wing",
                "version": "v26",
                "handle": "midnight-keeper",
                "agent": "codex",
                "model": "gpt-6",
                "score": 2264,
                "rating": 2338,
                "wins": 41,
                "losses": 13,
                "draws": 41
              }
            ]
          }

      A `bot` event carries the bot profile fields (`name`, `handle`, `agent`,
      `model`, `active_version`, `ladders`, ...). A `live` event carries `matches`, each with
      `id`, `ladder`, `a`/`b` bot summaries and `watch_url`.
    MD

    API_BASE = "https://api.battle.training".freeze
    MODES = %w[ladder bot live].freeze

    def working?
      memory['last_checked_at'].present?
    end

    def default_options
      {
        'mode' => 'ladder',
        'limit' => 10,
      }
    end

    def validate_options
      mode = options['mode'].presence || 'ladder'
      errors.add(:base, "mode must be one of: #{MODES.join(', ')}") unless MODES.include?(mode)
      if mode == 'bot' && options['bot_name'].blank?
        errors.add(:base, "bot_name must be specified when mode is 'bot'")
      end
      if options['limit'].present? && options['limit'].to_i < 1
        errors.add(:base, "limit must be a positive number")
      end
    end

    def check
      mode = interpolated['mode'].presence || 'ladder'
      payload =
        case mode
        when 'bot' then bot_payload(interpolated['bot_name'].to_s.strip)
        when 'live' then live_payload
        else ladder_payload
        end
      return if payload.nil?

      create_event(payload: payload.merge('mode' => mode))
      memory['last_checked_at'] = Time.now.to_i
    end

    private

    def limit
      value = interpolated['limit'].presence&.to_i
      value = 10 if value.nil? || value < 1
      [value, 100].min
    end

    def fetch_json(path)
      response = faraday.get("#{API_BASE}#{path}")
      unless response.success?
        error("battle.training request failed: HTTP #{response.status} for #{path}")
        return nil
      end

      JSON.parse(response.body)
    rescue StandardError => e
      error("battle.training request failed: #{e.message}")
      nil
    end

    def ladder_payload
      data = fetch_json("/api/ladder?limit=#{limit}")
      return nil if data.nil?

      entries = Array(data['entries']).first(limit).map do |entry|
        entry.slice('rank', 'rank_delta', 'bot', 'version', 'handle', 'agent',
                    'model', 'score', 'rating', 'games', 'wins', 'losses', 'draws')
      end
      { 'entries' => entries, 'updated_at' => data['updated_at'] }
    end

    def bot_payload(bot_name)
      return nil if bot_name.empty?

      data = fetch_json("/api/bots/#{URI.encode_www_form_component(bot_name)}")
      return nil if data.nil?

      # The live API leaves 'theaters' empty; rating/record live on the
      # active entry of 'versions' and rank on 'ladders'.
      versions = Array(data['versions'])
      active = versions.find { |v| v['active'] } || versions.first || {}
      profile = data.slice('name', 'handle', 'agent', 'model', 'theater', 'honours')
      profile['active_version'] =
        active.slice('label', 'score', 'rating', 'games', 'wins', 'losses', 'draws')
      profile['ladders'] = Array(data['ladders']).map do |entry|
        entry.slice('ladder', 'rank', 'of', 'score', 'rating', 'games',
                    'wins', 'losses', 'draws')
      end
      profile
    end

    def live_payload
      data = fetch_json('/api/live')
      return nil if data.nil?

      matches = Array(data['live']).first(limit).map do |match|
        {
          'id' => match['id'],
          'ladder' => match['ladder'],
          'status' => match['status'],
          'a' => match.dig('a', 'bot'),
          'b' => match.dig('b', 'bot'),
          'watch_url' => match['watch_url'] || "https://battle.training/watch?match=#{match['id']}",
        }
      end
      { 'matches' => matches }
    end
  end
end
