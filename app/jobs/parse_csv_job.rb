require "csv"

class ParseCsvJob < ApplicationJob
  queue_as :default

  def perform(csv_file_id)
    csv_file = CsvFile.find(csv_file_id)
    csv_file.update!(status: :parsing)

    charge_ids = []
    csv_file.raw_file.open do |file|
      CSV.foreach(file, headers: true) do |row|
        charge = csv_file.charges.create!(
          skey:                   row["skey"],
          pkey:                   row["pkey"],
          card_name:              row["card_name"],
          card_city:              row["card_city"],
          card_postal:            row["card_postal"],
          card_number:            row["card_number"],
          card_security_code:     row["card_security_code"],
          card_expiration_month:  row["card_expiration_month"],
          card_expiration_year:   row["card_expiration_year"],
          charge_amount:          row["charge_amount"],
          charge_currency:        row["charge_currency"],
          sub_merchant_id:        row["sub_merchant_id"],
          status:                 :pending
        )
        charge_ids << charge.id
      end
    end

    csv_file.update!(status: :parsed)
    charge_ids.each { |id| TokenizeChargeJob.perform_later(id) }
  rescue => e
    csv_file&.update!(status: :failed)
    raise
  end
end
