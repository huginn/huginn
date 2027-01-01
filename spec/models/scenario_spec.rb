require 'rails_helper'

describe Scenario do
  let(:new_instance) { users(:bob).scenarios.build(:name => "some scenario") }

  it_behaves_like HasGuid

  describe "validations" do
    before do
      expect(new_instance).to be_valid
    end

    it "validates the presence of name" do
      new_instance.name = ''
      expect(new_instance).not_to be_valid
    end

    it "validates the presence of user" do
      new_instance.user = nil
      expect(new_instance).not_to be_valid
    end

    it "validates tag_fg_color is hex color" do
      new_instance.tag_fg_color = '#N07H3X'
      expect(new_instance).not_to be_valid
      new_instance.tag_fg_color = '#BADA55'
      expect(new_instance).to be_valid
    end

    it "allows nil tag_fg_color" do
      new_instance.tag_fg_color = nil
      expect(new_instance).to be_valid
    end

    it "validates tag_bg_color is hex color" do
      new_instance.tag_bg_color = '#N07H3X'
      expect(new_instance).not_to be_valid
      new_instance.tag_bg_color = '#BADA55'
      expect(new_instance).to be_valid
    end

    it "allows nil tag_bg_color" do
      new_instance.tag_bg_color = nil
      expect(new_instance).to be_valid
    end

    it "validates icon is an icon name" do
      new_instance.icon = "x'><script>alert(1)</script>"
      expect(new_instance).not_to be_valid
      new_instance.icon = 'star'
      expect(new_instance).to be_valid
    end

    it "allows nil icon" do
      new_instance.icon = nil
      expect(new_instance).to be_valid
    end

    it "only allows Agents owned by user" do
      new_instance.agent_ids = [agents(:bob_website_agent).id]
      expect(new_instance).to be_valid

      new_instance.agent_ids = [agents(:jane_website_agent).id]
      expect(new_instance).not_to be_valid
    end
  end

  describe "counters" do
    it "maintains a counter cache on user" do
      expect {
        new_instance.save!
      }.to change { users(:bob).reload.scenario_count }.by(1)

      expect {
        new_instance.destroy
      }.to change { users(:bob).reload.scenario_count }.by(-1)
    end
  end

  context '#unique_agents' do
    it "equals agents when no agents are shared" do
      agent_ids        = scenarios(:bob_weather).agents.map(&:id).sort
      unique_agent_ids = scenarios(:bob_weather).send(:unique_agent_ids).sort
      expect(agent_ids).to eq(unique_agent_ids)
    end

    it "includes only agents that are not present in two scnearios" do
      unique_agent_ids = scenarios(:jane_weather).send(:unique_agent_ids)
      expect(unique_agent_ids).to eq([agents(:jane_rain_notifier_agent).id])
    end

    it "returns no agents when all are also used in a different scenario" do
      expect(scenarios(:jane_weather_duplicate).send(:unique_agent_ids)).to eq([])
    end
  end

  context '#destroy_with_mode' do
    it "only destroys the scenario when no mode is passed" do
      expect { scenarios(:jane_weather).destroy_with_mode('') }.not_to change(Agent, :count)
    end

    it "only destroys unique agents when 'unique_agents' is passed" do
      expect { scenarios(:jane_weather).destroy_with_mode('unique_agents') }.to change(Agent, :count).by(-1)
    end

    it "destroys all agents when 'all_agents' is passed" do
      expect { scenarios(:jane_weather).destroy_with_mode('all_agents') }.to change(Agent, :count).by(-2)
    end
  end

  describe "#last_run" do
    let(:scenario) { scenarios(:bob_weather) }
    let(:weather_agent) { agents(:bob_weather_agent) }
    let(:notifier_agent) { agents(:bob_rain_notifier_agent) }
    let(:now) { Time.zone.local(2026, 12, 1, 12) }

    before do
      scenario.agents.update_all(last_check_at: nil, last_receive_at: nil, last_event_at: nil,
                                 last_web_request_at: nil, last_error_log_at: nil, disabled: false)
    end

    it "is empty when no Agent has run" do
      expect(scenario.last_run.to_a).to eq([nil, nil, nil])
      expect(new_instance.last_run.to_a).to eq([nil, nil, nil])
    end

    %i[last_check_at last_receive_at last_event_at last_web_request_at].each do |column|
      it "takes #{column} into account" do
        weather_agent.update_columns(last_check_at: now - 1.day)
        notifier_agent.update_columns(column => now)
        expect(scenario.last_run.to_a).to eq([now, :succeeded, nil])
      end
    end

    it "fails when an Agent raised an error before its first run finished" do
      weather_agent.update_columns(last_error_log_at: now)
      notifier_agent.update_columns(last_receive_at: now - 1.hour)
      expect(scenario.last_run.to_a).to eq([now, :failed, weather_agent.id])
    end

    it "fails when an Agent logged an error during a run that finished" do
      weather_agent.update_columns(last_error_log_at: now - 5.seconds, last_check_at: now)
      expect(scenario.last_run.to_a).to eq([now, :failed, weather_agent.id])
    end

    it "points to the Agent that failed last" do
      weather_agent.update_columns(last_error_log_at: now - 1.hour)
      notifier_agent.update_columns(last_error_log_at: now)
      expect(scenario.last_run.failed_agent_id).to eq(notifier_agent.id)
    end

    it "succeeds again once the Agent has run without an error" do
      weather_agent.update_columns(last_error_log_at: now - 1.hour, last_check_at: now)
      expect(scenario.last_run.to_a).to eq([now, :succeeded, nil])
    end

    it "ignores errors of disabled Agents" do
      weather_agent.update_columns(last_error_log_at: now, disabled: true)
      notifier_agent.update_columns(last_receive_at: now - 1.hour)
      expect(scenario.last_run.to_a).to eq([now, :succeeded, nil])
    end

    it "is disabled when all Agents are disabled" do
      scenario.agents.update_all(disabled: true, last_check_at: now)
      expect(scenario.last_run.to_a).to eq([now, :disabled, nil])
    end
  end
end
