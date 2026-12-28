require 'rails_helper'

describe EventsController do
  before do
    expect(Event.where(:user_id => users(:bob).id).count).to be > 0
    expect(Event.where(:user_id => users(:jane).id).count).to be > 0
  end

  describe "GET index" do
    it "only returns Events created by Agents of the current user" do
      sign_in users(:bob), scope: :user
      get :index
      expect(assigns(:events).all? {|i| expect(i.user).to eq(users(:bob)) }).to be_truthy
    end

    it "keeps the English heading and source column on the unfiltered list" do
      sign_in users(:bob), scope: :user
      get :index
      page = Nokogiri::HTML(response.body)
      expect(page.at_css('.page-header .h2').text.strip).to eq('Your Events')
      expect(page.css('table.events th').map(&:text)).to include('Source')
    end

    it "lets a locale position the agent name and translate the re-emit prompt" do
      # Drop the locale list cached by earlier requests before adding :xx.
      I18n.reload!
      I18n.backend.store_translations(:xx, events: { index: {
        agent_title: '事件：%{agent}',
        agent_heading: '%{agent} 的事件',
        confirm_reemit: '重新发送这条事件吗？'
      } })
      agent = agents(:bob_website_agent)
      sign_in users(:bob), scope: :user
      I18n.with_locale(:xx) { get :index, params: { agent_id: agent } }

      page = Nokogiri::HTML(response.body)
      expect(page.title).to eq("事件：#{agent.name} - Huginn")
      expect(page.at_css('.page-header .h2').text.strip).to eq("#{agent.name} 的事件")
      expect(page.at_css('table.events a[data-method="post"]')['data-confirm']).to eq('重新发送这条事件吗？')
    ensure
      I18n.reload!
    end

    it "can filter by Agent" do
      sign_in users(:bob), scope: :user
      get :index, params: {:agent_id => agents(:bob_website_agent)}
      expect(assigns(:events).length).to eq(agents(:bob_website_agent).events.length)
      expect(assigns(:events).all? {|i| expect(i.agent).to eq(agents(:bob_website_agent)) }).to be_truthy

      expect {
        get :index, params: {:agent_id => agents(:jane_website_agent)}
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "GET show" do
    it "only shows Events for the current user" do
      sign_in users(:bob), scope: :user
      get :show, params: {:id => events(:bob_website_agent_event).to_param}
      expect(assigns(:event)).to eq(events(:bob_website_agent_event))

      expect {
        get :show, params: {:id => events(:jane_website_agent_event).to_param}
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "POST reemit" do
    before do
      request.env["HTTP_REFERER"] = "/events"
      sign_in users(:bob), scope: :user
    end

    it "clones and re-emits events" do
      expect {
        post :reemit, params: {:id => events(:bob_website_agent_event).to_param}
      }.to change { Event.count }.by(1)
      expect(Event.last.payload).to eq(events(:bob_website_agent_event).payload)
      expect(Event.last.agent).to eq(events(:bob_website_agent_event).agent)
      expect(Event.last.created_at.to_i).to be_within(2).of(Time.now.to_i)
    end

    it "can only re-emit Events for the current user" do
      expect {
        post :reemit, params: {:id => events(:jane_website_agent_event).to_param}
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "DELETE destroy" do
    it "only deletes events for the current user" do
      sign_in users(:bob), scope: :user
      expect {
        delete :destroy, params: {:id => events(:bob_website_agent_event).to_param}
      }.to change { Event.count }.by(-1)

      expect {
        delete :destroy, params: {:id => events(:jane_website_agent_event).to_param}
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
