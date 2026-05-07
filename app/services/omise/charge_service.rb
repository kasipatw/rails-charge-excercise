module Omise
  class ChargeService
    Result = Struct.new(:response, :success?, keyword_init: true)

    def self.call(token, charge)
      # TODO: POST token + amount + currency to Omise charge endpoint
      # Use charge.skey as the API secret key
      # Expected response: { "id" => "chrg_xxx", "status" => "successful", ... }
      # Return: Result.new(response: resp, success?: resp["status"] == "successful")
      raise NotImplementedError, "Omise::ChargeService not yet implemented"
    end
  end
end
