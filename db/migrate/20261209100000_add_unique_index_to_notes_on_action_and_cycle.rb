class AddUniqueIndexToNotesOnActionAndCycle < ActiveRecord::Migration[8.1]
  def change
    add_index :notes, [ :action_id, :cycle_id ], unique: true
  end
end
