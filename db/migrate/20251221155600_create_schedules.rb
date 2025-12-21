class CreateSchedules < ActiveRecord::Migration[8.1]
  def change
    create_table :schedules do |t|
      t.string :name
      t.integer :schedule_type
      t.date :start_date
      t.date :end_date
      t.text :description

      t.timestamps
    end
  end
end
