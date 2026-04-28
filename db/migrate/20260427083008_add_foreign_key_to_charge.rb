class AddForeignKeyToCharge < ActiveRecord::Migration[8.1]
  def change
    add_reference :charges, :csv_file, null: false, foreign_key: true
  end
end
