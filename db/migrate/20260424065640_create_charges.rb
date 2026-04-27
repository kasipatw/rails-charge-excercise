class CreateCharges < ActiveRecord::Migration[8.1]
  def change
    create_table :charges do |t|
      # t.references :file,                  null: false, foreign_key: true

      t.string     :skey
      t.string     :pkey

      t.string     :card_name,             null: false
      t.string     :card_city,             null: false
      t.string     :card_postal,           null: false
      t.string     :card_number,           null: false
      t.string     :card_security_code,    null: false
      t.string     :card_expiration_month, null: false, limit: 2
      t.string     :card_expiration_year,  null: false, limit: 4

      t.decimal    :charge_amount,         null: false, precision: 12, scale: 2
      t.string     :charge_currency,       null: false, limit: 3
      t.string     :sub_merchant_id,       null: true
      t.integer    :status,                null: false, default: 0

      t.timestamps null: false
    end

    add_index :charges, :status
  end
end
