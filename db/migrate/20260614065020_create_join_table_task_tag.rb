class CreateJoinTableTaskTag < ActiveRecord::Migration[8.1]
  def change
    add_index :tags_tasks, [ :task_id, :tag_id ], unique: true
    add_index :tags_tasks, [ :tag_id, :task_id ]
  end
end
