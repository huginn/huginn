class Scenario < ActiveRecord::Base
  include HasGuid

  LastRun = Struct.new(:time, :status, :failed_agent_id)

  belongs_to :user, counter_cache: :scenario_count, inverse_of: :scenarios
  has_many :scenario_memberships, dependent: :destroy, inverse_of: :scenario
  has_many :agents, through: :scenario_memberships, inverse_of: :scenarios

  validates_presence_of :name, :user

  validates_format_of :tag_fg_color, :tag_bg_color,
                      # Regex adapted from: http://stackoverflow.com/a/1636354/3130625
                      with: /\A#(?:[0-9a-fA-F]{3}){1,2}\z/, allow_nil: true,
                      message: "must be a valid hex color."

  validates_format_of :icon, with: /\A[\w-]*\z/, allow_nil: true,
                      message: "must be a valid icon name."

  validate :agents_are_owned

  def destroy_with_mode(mode)
    case mode
    when 'all_agents'
      Agent.destroy(agents.pluck(:id))
    when 'unique_agents'
      Agent.destroy(unique_agent_ids)
    end

    destroy
  end

  # When any of the Agents last ran, and whether the latest run of an enabled Agent logged an error.  The status is nil
  # if no enabled Agent has run yet.
  def last_run
    runs = agents.pluck(:id, :disabled, :last_error_log_at,
                        :last_check_at, :last_receive_at, :last_event_at, :last_web_request_at)
      .map { |id, disabled, error_at, *times| { id:, disabled:, error_at:, finished_at: times.compact.max } }
    enabled = runs.reject { |run| run[:disabled] }
    # An error can be logged shortly before its run finishes.  See WorkingHelpers#recent_error_logs?.
    failed = enabled.select { |run|
      run[:error_at] && (run[:finished_at].nil? || run[:error_at] > run[:finished_at] - 2.minutes)
    }.max_by { |run| run[:error_at] }

    status =
      if failed
        :failed
      elsif runs.any? && enabled.empty?
        :disabled
      elsif enabled.any? { |run| run[:finished_at] }
        :succeeded
      end

    LastRun.new(runs.flat_map { |run| run.values_at(:error_at, :finished_at) }.compact.max, status, failed&.fetch(:id))
  end

  def self.icons
    @icons ||= YAML.load_file(Rails.root.join('config/icons.yml'))
  end

  private

  def unique_agent_ids
    agents.joins(:scenario_memberships)
      .group('scenario_memberships.agent_id')
      .having('count(scenario_memberships.agent_id) = 1')
      .pluck('scenario_memberships.agent_id')
  end

  def agents_are_owned
    unless agents.all? { |s| s.user == user }
      errors.add(:agents, 'must be owned by you')
    end
  end
end
