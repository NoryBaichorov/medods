class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.string :name, null: false
      t.text :description
      t.datetime :date_of_execution
      t.string :status
      t.string :periodicity

      t.timestamps
    end
  end
end
