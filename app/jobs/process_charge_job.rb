class ProcessChargeJob < ApplicationJob
  queue_as :default

  def perform(charge_id)
    # TODO: implement API calls
    # 1. Create token via API → store response in Transaction#api_token_resp, Transaction#token
    # 2. Create charge via API using token → store response in Transaction#api_charge_resp
    # 3. Update charge status to :succeeded or :failed based on API response
    #
    # Each attempt should create a new Transaction record:
    #   charge = Charge.find(charge_id)
    #   charge.update!(status: :processing)
    #   transaction = charge.transactions.create!(status: :pending)
    #   ...
  end
end
