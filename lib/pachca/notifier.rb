# frozen_string_literal: true

require "uri"

require_relative "notifier/version"
require_relative "notifier/errors"
require_relative "notifier/util/http_client"

module Pachca
  class Notifier
    attr_reader :endpoint, :http_client, :http_options

    def initialize(webhook_url, http_client: Util::HTTPClient, http_options: {})
      @endpoint = parse_webhook_url(webhook_url)
      @http_client = http_client
      @http_options = http_options
    end

    # Отправляет текстовое сообщение: POST {"message": "..."}.
    # Дополнительные поля payload можно передать через keyword-аргументы.
    def message(text, **payload)
      if text.nil? || text.to_s.strip.empty?
        raise ArgumentError, "message can not be blank"
      end

      post(payload.merge(message: text))
    end

    # Отправляет произвольный JSON payload — для ботов с настроенным
    # шаблоном (Liquid/Mustache), где Пачка сама формирует текст из полей.
    def post(payload)
      http_client.post(endpoint, payload, http_options)
    end

    private

    def parse_webhook_url(webhook_url)
      uri = begin
        URI.parse(webhook_url.to_s)
      rescue URI::InvalidURIError
        nil
      end

      unless uri.is_a?(URI::HTTP) && uri.host
        raise ArgumentError, "webhook_url must be a valid http(s) URL, got: #{webhook_url.inspect}"
      end

      uri
    end
  end
end
