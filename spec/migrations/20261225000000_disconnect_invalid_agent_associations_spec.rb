require "rails_helper"
require Rails.root.join("db/migrate/20261225000000_disconnect_invalid_agent_associations")

describe DisconnectInvalidAgentAssociations do
  it "removes cross-user relationships and preserves same-user relationships" do
    source = agents(:bob_weather_agent)
    same_owner = agents(:bob_rain_notifier_agent)
    other_owner = agents(:jane_rain_notifier_agent)
    owned_link = links(:bob_rain_notifier_agent_link)
    foreign_link = Link.create!(source: source, receiver: other_owner)
    owned_control = ControlLink.create!(controller: source, control_target: same_owner)
    foreign_control = ControlLink.create!(controller: source, control_target: other_owner)
    owned_membership = source.scenario_memberships.find_by!(scenario: scenarios(:bob_weather))
    foreign_membership = ScenarioMembership.create!(agent: source, scenario: scenarios(:jane_weather))

    described_class.new.up

    [foreign_link, foreign_control, foreign_membership].each do |record|
      expect { record.reload }.to raise_error(ActiveRecord::RecordNotFound)
    end
    [owned_link, owned_control, owned_membership].each do |record|
      expect(record.reload).to be_persisted
    end
  end

  it "disables Agents with missing or unauthorized Services and preserves authorized bindings" do
    missing_service_agent = agents(:bob_website_agent)
    foreign_service_agent = agents(:bob_weather_agent)
    global_service_agent = agents(:bob_rain_notifier_agent)
    owned_service_agent = agents(:bob_twitter_user_agent)
    missing_service_agent.update_columns(service_id: Service.maximum(:id) + 1, disabled: false)
    foreign_service_agent.update_columns(service_id: services(:jane_generic).id, disabled: false)
    global_service_agent.update_columns(service_id: services(:global).id, disabled: false)

    described_class.new.up

    expect(missing_service_agent.reload).to have_attributes(service_id: nil, disabled: true)
    expect(foreign_service_agent.reload).to have_attributes(service_id: nil, disabled: true)
    expect(global_service_agent.reload).to have_attributes(service_id: services(:global).id, disabled: false)
    expect(owned_service_agent.reload.service_id).to eq(services(:generic).id)
  end
end
