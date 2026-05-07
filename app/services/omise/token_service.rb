module Omise
  class TokenService
    Result = Struct.new(:token, :response, :success?, keyword_init: true)

    def self.call(charge)
      # TODO: POST card data to Omise tokenization endpoint
      # Use charge.skey as the API secret key
      # Expected response: { "id" => "tokn_xxx", ... }
      # Return: Result.new(token: resp["id"], response: resp, success?: true/false)
      raise NotImplementedError, "Omise::TokenService not yet implemented"
    end
  end
end
