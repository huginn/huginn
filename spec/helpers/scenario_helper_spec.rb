require 'rails_helper'

describe ScenarioHelper do
  let(:scenario) { users(:bob).scenarios.build(name: 'Scene', tag_fg_color: '#AAAAAA', tag_bg_color: '#000000') }

  describe '#style_colors' do
    it 'returns a css style-formated version of the scenario foreground and background colors' do
      expect(style_colors(scenario)).to eq("color:#AAAAAA;background-color:#000000")
    end

    it 'defauls foreground and background colors' do
      scenario.tag_fg_color = nil
      scenario.tag_bg_color = nil
      expect(style_colors(scenario)).to eq("color:#FFFFFF;background-color:#5BC0DE")
    end
  end

  describe '#scenario_label' do
    it 'creates a scenario label with the scenario name' do
      expect(scenario_label(scenario)).to eq(
        '<span class="label scenario" style="color:#AAAAAA;background-color:#000000">Scene</span>'
      )
    end

    it 'creates a scenario label with the given text' do
      expect(scenario_label(scenario, 'Other')).to eq(
        '<span class="label scenario" style="color:#AAAAAA;background-color:#000000">Other</span>'
      )
    end
  end


  describe '#scenario_status' do
    it 'labels each status' do
      { succeeded: 'Succeeded', disabled: 'Disabled' }.each do |status, text|
        expect(scenario_status(Scenario::LastRun.new(Time.now, status))).to have_css('span.label', text:)
      end
    end

    it 'links a failure to the logs of the Agent' do
      last_run = Scenario::LastRun.new(Time.now, :failed, 42)
      expect(scenario_status(last_run)).to have_link('Failed', href: agent_path(42, tab: 'logs'))
    end

    it 'has no label before the first run' do
      expect(scenario_status(Scenario::LastRun.new)).to have_css('span.not-applicable')
    end
  end
end
