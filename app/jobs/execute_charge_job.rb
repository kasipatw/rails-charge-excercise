class ExecuteChargeJob < ApplicationJob
  queue_as :charge

  def perform(charge_id, transaction_id)
    charge = Charge.find(charge_id)
    transaction = Transaction.find(transaction_id)

    result = Omise::ChargeService.call(transaction.token, charge)
    status = result.success? ? :succeeded : :failed

    transaction.update!(api_charge_resp: result.response, status: status)
    charge.update!(status: status)
  rescue => e
    transaction&.update!(status: :failed)
    charge&.update!(status: :failed)
    raise
  end
end
