require 'rails_helper'

describe Agents::BattleTrainingAgent do
  let(:agent) do
    Agents::BattleTrainingAgent.create!(
      name: SecureRandom.uuid,
      user: users(:jane),
      options: agent_options
    )
  end

  let(:agent_options) { { 'mode' => 'ladder', 'limit' => 2 } }

  describe 'validation' do
    it 'rejects an unknown mode' do
      agent.options = { 'mode' => 'nope' }
      expect(agent).not_to be_valid
    end

    it 'requires bot_name in bot mode' do
      agent.options = { 'mode' => 'bot' }
      expect(agent).not_to be_valid
    end

    it 'accepts ladder mode without a bot name' do
      expect(agent).to be_valid
    end
  end

  describe '#check in ladder mode' do
    before do
      stub_request(:get, 'https://api.battle.training/api/ladder?limit=2')
        .to_return(
          status: 200,
          headers: { 'Content-Type' => 'application/json' },
          body: {
            updated_at: 123,
            entries: [
              { rank: 1, bot: 'alpha', version: 'v1', handle: 'h1', agent: 'codex',
                model: 'gpt-6', score: 2000, rating: 2100, games: 10, wins: 6, losses: 2, draws: 2 },
              { rank: 2, bot: 'beta', version: 'v3', handle: 'h2', agent: 'claude-code',
                model: 'claude', score: 1900, rating: 2000, games: 9, wins: 5, losses: 3, draws: 1 },
              { rank: 3, bot: 'gamma', version: 'v1', handle: 'h3', agent: 'codex',
                model: 'gpt-6', score: 1800, rating: 1900, games: 8, wins: 4, losses: 4, draws: 0 },
            ],
          }.to_json
        )
    end

    it 'emits the top entries trimmed to the limit' do
      expect { agent.check }.to change { agent.events.count }.by(1)
      payload = agent.events.last.payload
      expect(payload['mode']).to eq('ladder')
      expect(payload['entries'].map { |e| e['bot'] }).to eq(%w[alpha beta])
      expect(payload['entries'].first['score']).to eq(2000)
    end

    it 'marks the agent as working after a successful check' do
      agent.check
      expect(agent.working?).to be(true)
    end
  end

  describe '#check in bot mode' do
    let(:agent_options) { { 'mode' => 'bot', 'bot_name' => 'alpha' } }

    before do
      stub_request(:get, 'https://api.battle.training/api/bots/alpha')
        .to_return(
          status: 200,
          headers: { 'Content-Type' => 'application/json' },
          body: {
            name: 'alpha', handle: 'h1', agent: 'codex', model: 'gpt-6',
            theater: 'armor',
            theaters: {},
            ladders: [{ ladder: 'public', rank: 1, of: 500, score: 2000,
                        rating: 2100, games: 13, wins: 10, losses: 2, draws: 1 }],
            versions: [
              { id: 'ver_0', label: 'v2', active: false, rating: 2000 },
              { id: 'ver_1', label: 'v3', active: true, score: 2000,
                rating: 2100, games: 13, wins: 10, losses: 2, draws: 1 },
            ],
          }.to_json
        )
    end

    it 'emits the bot profile without version internals' do
      agent.check
      payload = agent.events.last.payload
      expect(payload['mode']).to eq('bot')
      expect(payload['name']).to eq('alpha')
      expect(payload.dig('active_version', 'label')).to eq('v3')
      expect(payload.dig('active_version', 'rating')).to eq(2100)
      expect(payload.dig('ladders', 0, 'rank')).to eq(1)
      expect(payload).not_to have_key('versions')
    end
  end

  describe '#check in live mode' do
    let(:agent_options) { { 'mode' => 'live', 'limit' => 5 } }

    before do
      stub_request(:get, 'https://api.battle.training/api/live')
        .to_return(
          status: 200,
          headers: { 'Content-Type' => 'application/json' },
          body: {
            live: [
              { id: 'm_1', ladder: 'public', status: 'running',
                a: { bot: 'alpha' }, b: { bot: 'beta' } },
            ],
          }.to_json
        )
    end

    it 'emits running matches with watch urls' do
      agent.check
      payload = agent.events.last.payload
      expect(payload['mode']).to eq('live')
      expect(payload['matches']).to eq(
        [{ 'id' => 'm_1', 'ladder' => 'public', 'status' => 'running',
           'a' => 'alpha', 'b' => 'beta',
           'watch_url' => 'https://battle.training/watch?match=m_1' }]
      )
    end
  end

  describe '#check when the API fails' do
    before do
      stub_request(:get, 'https://api.battle.training/api/ladder?limit=2')
        .to_return(status: 500, body: 'boom')
    end

    it 'emits no event' do
      expect { agent.check }.not_to change { agent.events.count }
    end
  end
end
