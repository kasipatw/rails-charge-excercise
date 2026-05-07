require "net/http"

module Omise
  class TokenService
    Result = Struct.new(:token, :response, :success?, keyword_init: true)

    VAULT_URL = ENV.fetch("VAULT_URL")
    PATH      = "/tokens"

    def self.call(charge)
      body = {
        "card[name]"             => charge.card_name,
        "card[number]"           => charge.card_number,
        "card[expiration_month]" => charge.card_expiration_month,
        "card[expiration_year]"  => charge.card_expiration_year,
        "card[city]"             => charge.card_city,
        "card[postal_code]"      => charge.card_postal,
        "card[security_code]"    => charge.card_security_code
      }

      # Token endpoint authenticates with the public key (pkey), not skey
      raw = post(VAULT_URL, PATH, body, charge.pkey)

      Result.new(
        token:    raw["id"],
        response: raw,
        success?: raw["object"] == "token"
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
        raise "Omise vault error #{response.code}: #{response.body}"
      end

      JSON.parse(response.body)
    end
    private_class_method :post
  end
end
