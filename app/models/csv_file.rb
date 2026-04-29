class CsvFile < ApplicationRecord
  has_one_attached :raw_file
  has_many :charges, dependent: :destroy
  has_many :transactions, through: :charges
  enum :status, { pending: 0, parsing: 1, parsed: 2, failed: 3 }
end
