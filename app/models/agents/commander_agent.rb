module Agents
  class CommanderAgent < Agent
    include AgentControllerConcern

    cannot_create_events!

    description <<~MD
      The Commander Agent is triggered by schedule or an incoming event, and commands other agents ("targets") to run, disable, configure, or enable themselves.

      # Action types

      Set `action` to one of the action types below:

      * `run`: Target Agents are run when this agent is triggered.

      * `disable`: Target Agents are disabled (if not) when this agent is triggered.

      * `enable`: Target Agents are enabled (if not) when this agent is triggered.
        * If the option `drop_pending_events` is set to `true`, pending events will be cleared before the agent is enabled.

      * `configure`: Target Agents have their options updated with the contents of `configure_options`. Set `nested_array_update_mode` to `merge`(default) or `replace` when configuring arrays that are nested within the `configure_options` hash.

      Here's a tip: you can use [Liquid](https://github.com/huginn/huginn/wiki/Formatting-Events-using-Liquid) templating to dynamically determine the action type.  For example:

      - To run selected agents only when a WeatherAgent reports sunny or cloudy conditions, use `{% if conditions contains 'Sunny' or conditions contains 'Cloudy' %}run{% endif %}`

      - To enable agents on rainy days and disable them otherwise, use `{% if conditions contains 'Rain' %}enable{% else %}disable{% endif %}`

      - If you want to update a WeatherAgent based on a UserLocationAgent, you could use `'action': 'configure'` and set 'configure_options' to `{ 'location': '{{_location_.latlng}}' }`.

      - When a target option should display an event value as literal text, use `{{ value | liquid_escape }}` in `configure_options`.  The filter preserves any Liquid syntax in the value as text when the target renders the option.

      - In templating, you can use the variable `target` to refer to each target agent, which has the following attributes: #{Agent::Drop.instance_methods(false).map { |m| "`#{m}`" }.to_sentence}.

      # Targets

      Select one or more agents as control targets. The Commander Agent evaluates `action` separately for each selected target and each incoming event.

      For example, select two targets and use these options.

          {
            "action": "{% if command == 'start' %}enable{% elsif command == 'stop' %}disable{% endif %}"
          }

      An event with `{"command":"start"}` enables both targets. An event with `{"command":"stop"}` disables both. Any other value renders an empty action and leaves them unchanged.

      To run only the target named by the event's numeric `agent_id`, use `{% if target.id == agent_id %}run{% endif %}`. Only selected targets are considered.
    MD

    def working?
      true
    end

    def check
      control!
    end

    def receive(incoming_events)
      incoming_events.each do |event|
        interpolate_with(event) do
          control!
        end
      end
    end
  end
end
