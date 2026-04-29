class Transaction < ApplicationRecord
  belongs_to :charge

  enum :status, { pending: 0, succeeded: 1, failed: 2 }
end
