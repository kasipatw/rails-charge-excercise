class Charge < ApplicationRecord
  belongs_to :csv_file
  has_many :transactions, dependent: :destroy

  enum :status, { pending: 0, processing: 1, succeeded: 2, failed: 3 }
end
