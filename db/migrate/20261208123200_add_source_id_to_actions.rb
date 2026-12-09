class AddSourceIdToActions < ActiveRecord::Migration[8.1]
  def change
    add_column :actions, :source_id, :string
    add_index :actions, [ :user_id, :kind, :source_id ], unique: true, where: "source_id IS NOT NULL"
  end
end
