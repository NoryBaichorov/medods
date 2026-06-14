class CreateTaskOccurrences < ActiveRecord::Migration[8.1]
  def change
    create_table :task_occurrences do |t|
      t.references :task, null: false, foreign_key: true
      t.date :occurrence_date, null: false
      t.string :status, null: false, default: "new"
      t.datetime :scheduled_at
      t.string :name
      t.text :description

      t.timestamps
    end

    add_index :task_occurrences, [ :task_id, :occurrence_date ], unique: true
    add_index :task_occurrences, :occurrence_date
    add_index :task_occurrences, :status
  end
end
