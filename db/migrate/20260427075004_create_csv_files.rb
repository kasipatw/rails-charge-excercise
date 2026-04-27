class CreateCsvFiles < ActiveRecord::Migration[8.1]
  def change
    create_table :csv_files do |t|
      t.string :file_name,  null: false
      t.integer :status,    null: false

      t.timestamps
    end
  end
end
