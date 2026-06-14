class RefactorTasksForRecurrence < ActiveRecord::Migration[8.1]
  def change
    remove_column :tasks, :date_of_execution, :datetime
    remove_column :tasks, :periodicity, :string

    rename_column :tasks, :status, :default_status
    change_column_default :tasks, :default_status, "new"
    change_column_null :tasks, :default_status, false, "new"

    add_column :tasks, :recurrence_type, :string, null: false, default: "none"
    add_column :tasks, :recurrence_interval, :integer, null: false, default: 1
    add_column :tasks, :recurrence_config, :jsonb, null: false, default: {}

    add_column :tasks, :starts_on, :date, null: false
    add_column :tasks, :ends_on, :date
    add_column :tasks, :scheduled_time, :time
    change_column_default :tasks, :starts_on, nil

    add_index :tasks, :recurrence_type
    add_index :tasks, :starts_on
    add_index :tasks, :ends_on
  end
end
