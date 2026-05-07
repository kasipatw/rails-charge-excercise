class TokenizeChargeJob < ApplicationJob
  queue_as :tokenize

  def perform(charge_id)
    charge = Charge.find(charge_id)
    charge.update!(status: :processing)
    transaction = charge.transactions.create!(status: :pending)

    result = Omise::TokenService.call(charge)
    transaction.update!(token: result.token, api_token_resp: result.response)

    ExecuteChargeJob.perform_later(charge.id, transaction.id)
  rescue => e
    transaction&.update!(status: :failed)
    charge&.update!(status: :failed)
    raise
  end
end
