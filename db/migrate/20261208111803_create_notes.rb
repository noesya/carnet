class CreateNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :notes, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :action, null: false, foreign_key: true, type: :uuid
      t.references :cycle, null: false, foreign_key: true, type: :uuid
      t.text :text

      t.timestamps
    end
  end
end
