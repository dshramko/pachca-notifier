# frozen_string_literal: true

RSpec.describe Pachca::Notifier do
  let(:webhook_url) { "https://api.pachca.com/webhooks/0123456789abcdef" }
  let(:http_client) { class_double(Pachca::Notifier::Util::HTTPClient) }

  subject(:notifier) { described_class.new(webhook_url, http_client: http_client) }

  describe "#initialize" do
    it "parses the webhook url into a URI" do
      expect(notifier.endpoint).to eq(URI.parse(webhook_url))
    end

    it "defaults to the built-in http client" do
      expect(described_class.new(webhook_url).http_client)
        .to eq(Pachca::Notifier::Util::HTTPClient)
    end

    it "defaults to empty http options" do
      expect(notifier.http_options).to eq({})
    end

    it "raises ArgumentError when url is nil" do
      expect { described_class.new(nil) }.to raise_error(ArgumentError, /webhook_url/)
    end

    it "raises ArgumentError when url is empty" do
      expect { described_class.new("") }.to raise_error(ArgumentError, /webhook_url/)
    end

    it "raises ArgumentError when url is not http(s)" do
      expect { described_class.new("ftp://example.com") }.to raise_error(ArgumentError, /webhook_url/)
    end

    it "raises ArgumentError when url is not a url at all" do
      expect { described_class.new("not a url") }.to raise_error(ArgumentError, /webhook_url/)
    end
  end

  describe "#message" do
    it "posts the message wrapped in a payload" do
      expect(http_client)
        .to receive(:post)
        .with(URI.parse(webhook_url), { message: "hello" }, {})

      notifier.message("hello")
    end

    it "merges extra payload fields" do
      expect(http_client)
        .to receive(:post)
        .with(URI.parse(webhook_url), { message: "hello", status: "ok" }, {})

      notifier.message("hello", status: "ok")
    end

    it "returns the http client response" do
      response = instance_double(Net::HTTPOK)
      allow(http_client).to receive(:post).and_return(response)

      expect(notifier.message("hello")).to eq(response)
    end

    it "raises ArgumentError when message is nil" do
      expect { notifier.message(nil) }.to raise_error(ArgumentError, /blank/)
    end

    it "raises ArgumentError when message is empty" do
      expect { notifier.message("") }.to raise_error(ArgumentError, /blank/)
    end

    it "raises ArgumentError when message is whitespace only" do
      expect { notifier.message("   \n") }.to raise_error(ArgumentError, /blank/)
    end
  end

  describe "#post" do
    it "passes an arbitrary payload through as-is" do
      payload = { client: "Иван Петров", amount: 15_000, status: "оплачен" }

      expect(http_client).to receive(:post).with(URI.parse(webhook_url), payload, {})

      notifier.post(payload)
    end

    it "passes http options from the constructor to the client" do
      options = { open_timeout: 5, read_timeout: 10 }
      notifier = described_class.new(webhook_url, http_client: http_client, http_options: options)

      expect(http_client).to receive(:post).with(URI.parse(webhook_url), { message: "hi" }, options)

      notifier.post(message: "hi")
    end
  end
end
