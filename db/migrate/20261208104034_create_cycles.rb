class CreateCycles < ActiveRecord::Migration[8.1]
  def change
    create_table :cycles, id: :uuid do |t|
      t.string :title
      t.text :description
      t.string :identifier
      t.boolean :active

      t.timestamps
    end
  end
end
