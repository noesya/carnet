class SetDefaultDurationInHoursOnActions < ActiveRecord::Migration[8.1]
  def up
    execute "UPDATE actions SET duration_in_hours = 1 WHERE duration_in_hours IS NULL"
    change_column_default :actions, :duration_in_hours, from: nil, to: 1
    change_column_null :actions, :duration_in_hours, false
  end

  def down
    change_column_null :actions, :duration_in_hours, true
    change_column_default :actions, :duration_in_hours, from: 1, to: nil
  end
end
