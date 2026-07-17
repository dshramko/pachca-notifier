# frozen_string_literal: true

require "net/http"
require "json"

module Pachca
  class Notifier
    module Util
      class HTTPClient
        class << self
          def post(uri, payload, options = {})
            new(uri, payload, options).call
          end
        end

        attr_reader :uri, :payload, :options

        def initialize(uri, payload, options = {})
          @uri = uri
          @payload = payload
          @options = options
        end

        def call
          response = http_obj.request(request_obj)

          unless response.is_a?(Net::HTTPSuccess)
            raise APIError, "Pachca webhook returned #{response.code}: #{response.body}"
          end

          response
        end

        private

        def request_obj
          request = Net::HTTP::Post.new(uri.request_uri, "Content-Type" => "application/json")
          request.body = payload.to_json
          request
        end

        def http_obj
          http = Net::HTTP.new(uri.host, uri.port)
          http.use_ssl = (uri.scheme == "https")

          options.each do |option, value|
            http.send("#{option}=", value)
          end

          http
        end
      end
    end
  end
end
