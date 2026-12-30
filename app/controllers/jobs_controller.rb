class JobsController < ApplicationController
  before_action :authenticate_admin!

  def index
    jobs = Delayed::Job.order(Arel.sql("coalesce(failed_at,'1000-01-01'), run_at asc"))
    page = params[:page]
    page = jobs.page(1).total_pages if page.to_s == 'last'
    @jobs = jobs.page(page)

    respond_to do |format|
      format.html { render layout: !request.xhr? }
      format.json { render json: @jobs }
    end
  end

  def destroy
    @job = Delayed::Job.find(params[:id])

    respond_to do |format|
      if !running? && @job.destroy
        format.html { redirect_to jobs_path, notice: "Job deleted." }
        format.json { head :no_content }
      else
        format.html { redirect_to jobs_path, alert: 'Can not delete a running job.' }
        format.json { render json: @job.errors, status: :unprocessable_entity }
      end
    end
  end

  def run
    @job = Delayed::Job.find(params[:id])
    enqueued = @job.with_lock {
      next false if running?

      attributes = { run_at: Time.current, last_error: nil }
      attributes.merge!(failed_job_reset) if @job.failed_at?
      @job.update!(attributes)
    }

    respond_to do |format|
      if enqueued
        format.html { redirect_to jobs_path, notice: "Job enqueued." }
        format.json { render json: @job, status: :ok }
      else
        format.html { redirect_to jobs_path, alert: 'Can not enqueue a running job.' }
        format.json { render json: @job.errors, status: :unprocessable_entity }
      end
    end
  end

  def retry_queued
    @jobs = Delayed::Job.awaiting_retry.update_all(run_at: Time.zone.now)
    
    respond_to do |format|
      format.html { redirect_to jobs_path, notice: "Queued jobs getting retried." }
      format.json { head :no_content }
    end
  end

  def retry_failed
    Delayed::Job.failed_jobs.update_all(failed_job_reset.merge(run_at: Time.current, last_error: nil))

    respond_to do |format|
      format.html { redirect_to jobs_path, notice: "Failed jobs enqueued." }
      format.json { head :no_content }
    end
  end

  def destroy_failed
    Delayed::Job.where.not(failed_at: nil).delete_all

    respond_to do |format|
      format.html { redirect_to jobs_path, notice: "Failed jobs removed." }
      format.json { head :no_content }
    end
  end

  def destroy_all
    Delayed::Job.where(locked_at: nil).delete_all

    respond_to do |format|
      format.html { redirect_to jobs_path, notice: "All jobs removed." }
      format.json { head :no_content }
    end
  end

  private

  def failed_job_reset
    { attempts: 0, failed_at: nil, locked_at: nil, locked_by: nil }
  end

  def running?
    (@job.locked_at || @job.locked_by) && @job.failed_at.nil?
  end
end
