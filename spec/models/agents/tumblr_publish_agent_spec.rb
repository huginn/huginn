require 'rails_helper'

describe Agents::TumblrPublishAgent do
  describe "Should create post" do
    before do
      @opts = {
        :blog_name => "huginnbot.tumblr.com",
        :post_type => "text",
        :expected_update_period_in_days => "2",
        :options => {
          :title => "{{title}}",
          :body => "{{body}}",
        },
      }

      @checker = Agents::TumblrPublishAgent.new(:name => "HuginnBot", :options => @opts)
      @checker.service = services(:generic)
      @checker.user = users(:bob)
      @checker.save!

      @event = Event.new
      @event.agent = agents(:bob_weather_agent)
      @event.payload = { :title => "Gonna rain...", :body => 'San Francisco is gonna get wet' }
      @event.save!

      @post_body = {
        id: 5,
        title: "Gonna rain...",
        link: "http://huginnbot.tumblr.com/gonna-rain..."
      }
      allow_any_instance_of(Agents::TumblrPublishAgent).to receive(:tumblr) {
        double.tap { |obj|
          allow(obj).to receive(:text).with(anything, anything) { { id: "5" } }
          allow(obj).to receive(:posts).with("huginnbot.tumblr.com", { id: "5" }) { { posts: [@post_body] } }
        }
      }

    end

    describe '#receive' do
      it 'should publish any payload it receives' do
        Agents::TumblrPublishAgent.async_receive(@checker.id, [@event.id])
        expect(@checker.events.count).to eq(1)
        expect(@checker.events.first.payload['post_id']).to eq('5')
        expect(@checker.events.first.payload['published_post']).to eq('[huginnbot.tumblr.com] text')
        expect(@checker.events.first.payload["post"]).to eq @post_body.deep_stringify_keys
      end
    end
  end

  describe "Should handle tumblr error" do
    before do
      @opts = {
        :blog_name => "huginnbot.tumblr.com",
        :post_type => "text",
        :expected_update_period_in_days => "2",
        :options => {
          :title => "{{title}}",
          :body => "{{body}}",
        },
      }

      @checker = Agents::TumblrPublishAgent.new(:name => "HuginnBot", :options => @opts)
      @checker.service = services(:generic)
      @checker.user = users(:bob)
      @checker.save!

      @event = Event.new
      @event.agent = agents(:bob_weather_agent)
      @event.payload = { :title => "Gonna rain...", :body => 'San Francisco is gonna get wet' }
      @event.save!

      allow_any_instance_of(Agents::TumblrPublishAgent).to receive(:tumblr) {
        double.tap { |obj|
          allow(obj).to receive(:text).with(anything, anything) { { status: 401, msg: "Not Authorized" } }
        }
      }
    end

    describe '#receive' do
      it 'should publish any payload it receives and handle error' do
        Agents::TumblrPublishAgent.async_receive(@checker.id, [@event.id])
        expect(@checker.events.count).to eq(0)
      end

      it 'publishes the remaining events after one fails' do
        failed_event = @event.dup.tap(&:save!)
        allow_any_instance_of(Agents::TumblrPublishAgent).to receive(:publish_post)
          .and_return({ status: 401, msg: "Not Authorized" }, { id: "5" })
        allow_any_instance_of(Agents::TumblrPublishAgent).to receive(:get_post).and_return({ id: 5 })

        Agents::TumblrPublishAgent.async_receive(@checker.id, [failed_event.id, @event.id])
        expect(@checker.events.count).to eq(1)
        expect(@checker.events.first.payload['post_id']).to eq('5')
      end
    end
  end
end
