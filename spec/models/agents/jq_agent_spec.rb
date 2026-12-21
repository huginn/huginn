require 'rails_helper'

describe Agents::JqAgent do
  def create_event(payload)
    agents(:jane_weather_agent).events.create!(payload: payload)
  end

  let!(:agent) {
    Agents::JqAgent.create!(
      name: 'somename',
      options: {
        filter: '.+{"total": .numbers | add} | del(.numbers)'
      },
      user: users(:jane)
    )
  }

  describe '.should_run?' do
    it 'should be true' do
      expect(Agents::JqAgent).to be_should_run
    end

    context 'when not enabled' do
      before do
        allow(ENV).to receive(:[]) { nil }
        allow(ENV).to receive(:[]).with('USE_JQ') { nil }
      end

      it 'should be false' do
        expect(Agents::JqAgent).not_to be_should_run
      end
    end

    context 'when jq command is not available' do
      before do
        allow(Agents::JqAgent).to receive(:jq_version) { nil }
      end

      it 'should be false' do
        expect(Agents::JqAgent).not_to be_should_run
      end
    end
  end

  describe 'validation' do
    before do
      expect(agent).to be_valid
    end

    it 'should validate filter' do
      agent.options.delete(:filter)
      expect(agent).not_to be_valid

      agent.options[:filter] = [1]
      expect(agent).not_to be_valid

      # An empty expression is OK
      agent.options[:filter] = ''
      expect(agent).to be_valid
    end

    it 'should validate variables' do
      agent.options[:variables] = []
      expect(agent).not_to be_valid

      agent.options[:variables] = ''
      expect(agent).not_to be_valid

      agent.options[:variables] = { 'x' => [1, 2, 3] }
      expect(agent).to be_valid
    end
  end

  describe '#receive' do
    let!(:event) { create_event({ name: 'foo', numbers: [1, 2, 3, 4] }) }

    it 'does not load modules from the filesystem after Liquid interpolation' do
      Dir.mktmpdir do |directory|
        File.write(File.join(directory, 'data.json'), '{"secret":"test"}')
        File.write(File.join(directory, 'data.jq'), 'def data: {secret: "test"};')
        search = JSON.dump(directory)
        filters = [
          "import \"data\" as $data {search:#{search}}; $data[0]",
          "module {}; # comment\ninclude \"data\" {search:#{search}}; data"
        ]
        agent.update!(options: { filter: '{{ filter }}' })

        filters.each do |filter|
          input = create_event(filter: filter)
          expect { agent.receive([input]) }.not_to change(Event, :count)
          expect(agent.logs.first.message).to include('Error output from jq')
        end
      end
    end

    it 'supports jq definitions and fields named import or include' do
      agent.update!(options: { filter: 'def transform: {import: .name, include: "include"}; transform' })
      expect { agent.receive([event]) }.to change(Event, :count).by(1)
      expect(agent.events.last.payload).to eq('import' => 'foo', 'include' => 'include')
    end

    it 'disables runtime module metadata lookup' do
      agent.update!(options: { filter: '"data" | modulemeta' })
      expect { agent.receive([event]) }.not_to change(Event, :count)
      expect(agent.logs.first.message).to include('Module loading is disabled')
    end

    ['env', '$ENV'].each do |filter|
      it "does not expose the server environment through #{filter}" do
        original = ENV['JQ_AGENT_TEST_SECRET']
        begin
          ENV['JQ_AGENT_TEST_SECRET'] = 'test-secret'
          agent.update!(options: { filter: })

          expect { agent.receive([event]) }.to change(Event, :count).by(1)
          expect(agent.events.last.payload).to eq({})
        ensure
          original.nil? ? ENV.delete('JQ_AGENT_TEST_SECRET') : ENV['JQ_AGENT_TEST_SECRET'] = original
        end
      end
    end

    it 'should filter an event and create a single event if the result is an object' do
      expect {
        agent.receive([event])
      }.to change(Event, :count).by(1)

      created_event = agent.events.last

      expect(created_event.payload).to eq({
        'name' => 'foo',
        'total' => 10
      })
    end

    it 'should filter an event and create no event if the result is an empty array' do
      agent.update!(options: { filter: '[]' })

      expect {
        agent.receive([event])
      }.not_to change(Event, :count)
    end

    it 'should filter an event and create no event if the result is a scalar value' do
      agent.update!(options: { filter: '.numbers | add' })

      expect {
        agent.receive([event])
      }.not_to change(Event, :count)
    end

    it 'should filter an event and create no event if the result is an array of scalar values' do
      agent.update!(options: { filter: '.numbers' })

      expect {
        agent.receive([event])
      }.not_to change(Event, :count)
    end

    it 'should filter an event and create multiple events if the result is an array of objects' do
      agent.update!(options: { filter: '. as $original | .numbers[] | $original + { "number": . } | del(.numbers)' })

      expect {
        agent.receive([event])
      }.to change(Event, :count).by(4)

      created_events = agent.events.limit(4)

      expect(created_events.map(&:payload)).to eq([
        {
          'name' => 'foo',
          'number' => 4
        },
        {
          'name' => 'foo',
          'number' => 3
        },
        {
          'name' => 'foo',
          'number' => 2
        },
        {
          'name' => 'foo',
          'number' => 1
        }
      ])
    end

    it 'should reference passed in variables and filter an event' do
      agent.update!(
        options: {
          filter: '.+{ "extra": $somevar }',
          variables: {
            somevar: { foo: ['bar', 'baz'] }
          }
        }
      )

      expect {
        agent.receive([event])
      }.to change(Event, :count).by(1)

      created_event = agent.events.last

      expect(created_event.payload).to eq({
        'name' => 'foo',
        'numbers' => [1, 2, 3, 4],
        'extra' => { 'foo' => ['bar', 'baz'] }
      })
    end
  end
end
