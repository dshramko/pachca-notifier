# frozen_string_literal: true

RSpec.describe Pachca::Notifier::Util::HTTPClient do
  let(:uri) { URI.parse("https://api.pachca.com/webhooks/0123456789abcdef") }
  let(:payload) { { message: "hello" } }
  let(:response) { Net::HTTPOK.new("1.1", "200", "OK") }
  let(:http) { instance_double(Net::HTTP, :use_ssl= => nil, request: response) }

  before do
    allow(Net::HTTP).to receive(:new).and_return(http)
  end

  describe ".post" do
    it "connects to the host and port from the uri" do
      described_class.post(uri, payload)

      expect(Net::HTTP).to have_received(:new).with("api.pachca.com", 443)
    end

    it "enables ssl for https urls" do
      described_class.post(uri, payload)

      expect(http).to have_received(:use_ssl=).with(true)
    end

    it "disables ssl for http urls" do
      described_class.post(URI.parse("http://example.com/hook"), payload)

      expect(http).to have_received(:use_ssl=).with(false)
    end

    it "sends a POST request with a JSON body and content type" do
      described_class.post(uri, payload)

      expect(http).to have_received(:request) do |request|
        expect(request).to be_a(Net::HTTP::Post)
        expect(request.path).to eq("/webhooks/0123456789abcdef")
        expect(request["Content-Type"]).to eq("application/json")
        expect(JSON.parse(request.body)).to eq("message" => "hello")
      end
    end

    it "applies http options to the connection" do
      allow(http).to receive(:open_timeout=)
      allow(http).to receive(:read_timeout=)

      described_class.post(uri, payload, open_timeout: 5, read_timeout: 10)

      expect(http).to have_received(:open_timeout=).with(5)
      expect(http).to have_received(:read_timeout=).with(10)
    end

    it "returns the response on success" do
      expect(described_class.post(uri, payload)).to eq(response)
    end

    context "when the webhook responds with an error" do
      let(:response) do
        Net::HTTPNotFound.new("1.1", "404", "Not Found").tap do |resp|
          allow(resp).to receive(:body).and_return('{"error":"not found"}')
        end
      end

      it "raises APIError with the status code and body" do
        expect { described_class.post(uri, payload) }
          .to raise_error(Pachca::Notifier::APIError, /404.*not found/m)
      end
    end
  end
end
