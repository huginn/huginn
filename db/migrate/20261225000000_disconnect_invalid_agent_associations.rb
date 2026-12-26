class DisconnectInvalidAgentAssociations < ActiveRecord::Migration[8.1]
  def up
    remove_cross_user_links("links", "source_id", "agents", "receiver_id")
    remove_cross_user_links("control_links", "controller_id", "agents", "control_target_id")
    remove_cross_user_links("scenario_memberships", "agent_id", "scenarios", "scenario_id")

    execute <<~SQL
      UPDATE agents SET service_id = NULL, disabled = TRUE
      WHERE service_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM services
        WHERE services.id = agents.service_id
          AND (services.global = TRUE OR services.user_id = agents.user_id)
      )
    SQL
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end

  private

  def remove_cross_user_links(table, agent_key, target_table, target_key)
    execute <<~SQL
      DELETE FROM #{table} WHERE EXISTS (
        SELECT 1 FROM agents CROSS JOIN #{target_table} AS targets
        WHERE agents.id = #{table}.#{agent_key}
          AND targets.id = #{table}.#{target_key}
          AND (agents.user_id <> targets.user_id OR agents.user_id IS NULL OR targets.user_id IS NULL)
      )
    SQL
  end
end
