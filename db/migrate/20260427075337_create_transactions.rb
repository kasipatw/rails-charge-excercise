class CreateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :transactions do |t|
      t.references :charge,     null: false, foreign_key: true
      t.string :token
      t.json :api_token_resp
      t.json :api_charge_resp
      t.integer :status,        null: false, default: 0
      t.timestamps
    end
  end
end
