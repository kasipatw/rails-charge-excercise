class AddIndexToCsvFile < ActiveRecord::Migration[8.1]
  def change
    add_index :csv_files, :status
  end
end
