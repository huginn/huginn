require 'rails_helper'

describe JobsController do
  describe "GET index" do
    before do
      async_handler_yaml =
        "--- !ruby/object:ActiveJob::QueueAdapters::DelayedJobAdapter::JobWrapper\njob_data:\n  job_class: AgentCheckJob\n  job_id: 123id\n  queue_name: default\n  arguments:\n  - %d\n"

      Delayed::Job.create!(handler: async_handler_yaml % [agents(:jane_website_agent).id])
      Delayed::Job.create!(handler: async_handler_yaml % [agents(:bob_website_agent).id])
      Delayed::Job.create!(handler: async_handler_yaml % [agents(:jane_weather_agent).id])
      agents(:jane_website_agent).destroy
      Delayed::Job.create!(handler: async_handler_yaml % [agents(:bob_weather_agent).id], locked_at: Time.now, locked_by: 'test')

      expect(Delayed::Job.count).to be > 0
    end

    it "does not allow normal users" do
      expect(users(:bob)).not_to be_admin
      sign_in users(:bob), scope: :user
      expect(get(:index)).to redirect_to(root_path)
    end

    it "returns all jobs" do
      expect(users(:jane)).to be_admin
      sign_in users(:jane), scope: :user
      get :index
      expect(assigns(:jobs).length).to eq(4)
      assert_select 'a[href=?][data-method="post"][data-confirm]', retry_failed_jobs_path, /Retry failed jobs/
    end

    it "returns the last page of jobs when page is last" do
      expect(users(:jane)).to be_admin
      sign_in users(:jane), scope: :user
      failed = Delayed::Job.create(failed_at: Time.now)
      original_per_page = Delayed::Job.default_per_page

      begin
        Delayed::Job.paginates_per 2
        get :index, params: { page: 'last' }
      ensure
        Delayed::Job.paginates_per original_per_page
      end

      jobs = assigns(:jobs)
      expect(jobs.current_page).to eq(jobs.total_pages)
      expect(jobs.current_page).to be > 1
      expect(jobs).to include(failed)
      expect(jobs.last).to eq(failed)
    end
  end

  describe "DELETE destroy" do
    before do
      @not_running = Delayed::Job.create
      @running = Delayed::Job.create(locked_at: Time.now, locked_by: 'test')
      sign_in users(:jane), scope: :user
    end

    it "destroy a job which is not running" do
      expect { delete :destroy, params: {id: @not_running.id} }.to change(Delayed::Job, :count).by(-1)
    end

    it "does not destroy a running job" do
      expect { delete :destroy, params: {id: @running.id} }.to change(Delayed::Job, :count).by(0)
    end
  end

  describe "PUT run" do
    before do
      @not_running = Delayed::Job.create(run_at: Time.now - 1.hour)
      @running = Delayed::Job.create(locked_at: Time.now, locked_by: 'test')
      @failed = Delayed::Job.create(run_at: Time.now - 1.hour, locked_at: Time.now, failed_at: Time.now)
      sign_in users(:jane), scope: :user
    end

    it "queue a job which is not running" do
      expect { put :run, params: {id: @not_running.id} }.to change { @not_running.reload.run_at }
    end

    it "queue a job that failed" do
      expect { put :run, params: {id: @failed.id} }.to change { @failed.reload.run_at }
    end

    it "clears a failed job's stale reservation and retry count" do
      @failed.update!(locked_by: "dead worker", attempts: 5, last_error: "previous worker exited")

      put :run, params: { id: @failed.id }

      expect(@failed.reload).to have_attributes(
        attempts: 0, failed_at: nil, last_error: nil, locked_at: nil, locked_by: nil
      )
    end

    it "not queue a running job" do
      expect { put :run, params: { id: @running.id } }.not_to(change { @running.reload.run_at })
    end
  end

  describe "DELETE destroy_failed" do
    before do
      @failed = Delayed::Job.create(failed_at: Time.now - 1.minute)
      @running = Delayed::Job.create(locked_at: Time.now, locked_by: 'test')
      @pending = Delayed::Job.create
      sign_in users(:jane), scope: :user
    end

    it "just destroy failed jobs" do
      expect { delete :destroy_failed }.to change(Delayed::Job, :count).by(-1)
    end
  end

  describe "DELETE destroy_all" do
    before do
      @failed = Delayed::Job.create(failed_at: Time.now - 1.minute)
      @running = Delayed::Job.create(locked_at: Time.now, locked_by: 'test')
      @pending = Delayed::Job.create
      sign_in users(:jane), scope: :user
    end

    it "destroys all jobs" do
      expect { delete :destroy_all }.to change(Delayed::Job, :count).by(-2)
      expect(Delayed::Job.find(@running.id)).to be
    end
  end

  describe "POST retry_failed" do
    let!(:failed) do
      Delayed::Job.create!(attempts: 5, last_error: 'timeout', failed_at: 1.hour.ago,
                           locked_at: 1.hour.ago, locked_by: 'dead worker', run_at: 1.hour.ago)
    end

    it "requeues all failed jobs without touching queued or running jobs" do
      sign_in users(:jane), scope: :user
      another = Delayed::Job.create!(failed_at: 1.hour.ago)
      queued = Delayed::Job.create!(attempts: 1, run_at: 1.hour.from_now)
      running = Delayed::Job.create!(locked_at: Time.current, locked_by: 'worker')
      untouched = [queued.attributes, running.attributes]

      post :retry_failed

      expect(response).to redirect_to(jobs_path)
      [failed, another].each do |job|
        expect(job.reload).to have_attributes(
          attempts: 0, failed_at: nil, last_error: nil, locked_at: nil, locked_by: nil,
          run_at: be_within(2.seconds).of(Time.current)
        )
      end
      expect([queued.reload.attributes, running.reload.attributes]).to eq(untouched)
    end

    it "returns no content for JSON and leaves retried jobs alone on a second request" do
      sign_in users(:jane), scope: :user
      post :retry_failed, format: :json
      expect(response).to have_http_status(:no_content)
      expect { post :retry_failed, format: :json }.not_to change { failed.reload.attributes }
    end

    it "does not allow normal users" do
      sign_in users(:bob), scope: :user
      expect { post :retry_failed }.not_to change { failed.reload.attributes }
      expect(response).to redirect_to(root_path)
    end
  end

  describe "POST retry_queued" do
    before do
      @not_running = Delayed::Job.create(run_at: Time.zone.now - 1.hour)
      @not_running.update_attribute(:attempts, 1)
      sign_in users(:jane), scope: :user
    end

    it "run the queued job" do
      expect(Delayed::Job.last.run_at.to_i).not_to be_within(2).of(Time.zone.now.to_i)
      post :retry_queued
      expect(Delayed::Job.last.run_at.to_i).to be_within(2).of(Time.zone.now.to_i)
    end
  end
end
