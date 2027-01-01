module ScenarioHelper
  def style_colors(scenario)
    {
      color: scenario.tag_fg_color || default_scenario_fg_color,
      background_color: scenario.tag_bg_color || default_scenario_bg_color
    }.map { |key, value| "#{key.to_s.dasherize}:#{value}" }.join(';')
  end

  def scenario_label(scenario, text = nil)
    text ||= scenario.name
    content_tag :span, text, class: 'label scenario', style: style_colors(scenario)
  end

  def scenario_status(last_run)
    case last_run.status
    when :failed
      link_to 'Failed', agent_path(last_run.failed_agent_id, tab: 'logs'), class: 'label label-danger'
    when :disabled
      content_tag :span, 'Disabled', class: 'label label-warning'
    when :succeeded
      content_tag :span, 'Succeeded', class: 'label label-success'
    else
      content_tag :span, nil, class: 'not-applicable'
    end
  end

  def default_scenario_bg_color
    '#5BC0DE'
  end

  def default_scenario_fg_color
    '#FFFFFF'
  end
end
