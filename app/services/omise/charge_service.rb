require "net/http"

module Omise
  class ChargeService
    Result = Struct.new(:response, :success?, keyword_init: true)

    API_URL = ENV.fetch("API_URL")
    PATH    = "/charges"

    def self.call(token, charge)
      body = {
        card:     token,
        currency: charge.charge_currency,
        # Omise expects amount in smallest currency unit (e.g. satang for THB: 100 THB = 10000)
        amount:   (charge.charge_amount * 100).to_i
      }

      # Charge endpoint authenticates with the secret key (skey)
      raw = post(API_URL, PATH, body, charge.skey)

      Result.new(
        response: raw,
        # failure_code is nil when charge is successful or still pending
        success?: raw["object"] == "charge" && raw["failure_code"].nil?
      )
    end

    def self.post(base_url, path, body, secret_key)
      uri  = URI("#{base_url}#{path}")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == "https"

      request = Net::HTTP::Post.new(uri)
      request.basic_auth(secret_key, "")
      request.content_type = "application/x-www-form-urlencoded"
      request.body         = URI.encode_www_form(body)

      response = http.request(request)

      if response.code.to_i >= 500
        raise "Omise API error #{response.code}: #{response.body}"
      end

      JSON.parse(response.body)
    end
    private_class_method :post
  end
end
