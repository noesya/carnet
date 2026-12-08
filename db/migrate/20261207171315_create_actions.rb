class CreateActions < ActiveRecord::Migration[8.1]
  def change
    create_table :actions, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.string :title
      t.text :description
      t.string :url
      t.datetime :occurred_at
      t.integer :duration_in_hours
      t.integer :kind, default: 0

      t.timestamps
    end
  end
end
