class AddColumnInTasks < ActiveRecord::Migration[8.0]
  def change
    add_column :tasks, :status, :string
    add_column :tasks, :due_date, :date
    add_column :tasks, :priority, :string
  end
end
