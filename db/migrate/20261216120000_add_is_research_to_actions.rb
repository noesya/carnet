class AddIsResearchToActions < ActiveRecord::Migration[8.1]
  def up
    add_column :actions, :is_research, :boolean, default: false, null: false
    execute "UPDATE actions SET is_research = true WHERE EXISTS (SELECT 1 FROM notes WHERE notes.action_id = actions.id AND trim(notes.text) <> '')"
  end

  def down
    remove_column :actions, :is_research
  end
end
