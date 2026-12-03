# frozen_string_literal: true

require "test_helper"

module RickAndMorty
  class ClientTest < Minitest::Test
    def setup
      @sleeps = []
      @client = Client.new("#{API_URL}/", sleeper: ->(seconds) { @sleeps << seconds })
    end

    def test_sends_headers_and_parses_json_with_symbol_keys
      stub_request(:get, "#{API_URL}/character?page=2")
        .with(headers: { "Accept" => "application/json", "User-Agent" => "rick_and_morty-ruby/#{VERSION}" })
        .to_return(body: json_body(results: [{ id: 21 }]))

      assert_equal({ results: [{ id: 21 }] }, @client.get("character", query: { page: 2, name: nil }))
    end

    def test_retries_rate_limited_requests_with_exponential_backoff
      stub_request(:get, "#{API_URL}/episode")
        .to_return({ status: 429 }, { status: 429 }, { body: json_body(ok: true) })

      assert_equal({ ok: true }, @client.get("episode"))
      assert_equal [1.0, 2.0], @sleeps
    end

    def test_honors_retry_after_header
      stub_request(:get, "#{API_URL}/episode")
        .to_return({ status: 429, headers: { "Retry-After" => "5" } }, { body: "{}" })

      @client.get("episode")

      assert_equal [5.0], @sleeps
    end

    def test_raises_rate_limit_error_after_max_retries
      client = Client.new("#{API_URL}/", max_retries: 1, backoff: 0.5, sleeper: ->(seconds) { @sleeps << seconds })
      stub_request(:get, "#{API_URL}/episode").to_return(status: 429, body: json_body(error: "slow down"))

      error = assert_raises(RateLimitError) { client.get("episode") }

      assert_equal 429, error.status
      assert_equal "[429] slow down", error.message
      assert_equal [0.5], @sleeps
      assert_kind_of ClientError, error
    end

    def test_client_errors
      stub_request(:get, "#{API_URL}/character/abc").to_return(status: [400, "Bad Request"], body: "[]")

      error = assert_raises(ClientError) { @client.get("character/abc") }

      assert_equal 400, error.status
      assert_equal "[400] Bad Request", error.message
    end

    def test_server_errors_include_the_api_message
      stub_request(:get, "#{API_URL}/character/abc")
        .to_return(status: 500, body: json_body(error: "Hey! you must provide an id"))

      error = assert_raises(ServerError) { @client.get("character/abc") }

      assert_equal "[500] Hey! you must provide an id", error.message
    end

    def test_unexpected_statuses_raise_http_error
      stub_request(:get, "#{API_URL}/episode").to_return(status: [301, "Moved Permanently"])

      error = assert_raises(HTTPError) { @client.get("episode") }

      assert_equal "[301] Moved Permanently", error.message
    end

    def test_invalid_json_raises_error
      stub_request(:get, "#{API_URL}/episode").to_return(body: "<html>")

      assert_raises(Error) { @client.get("episode") }
    end

    def test_http_error_status_is_optional
      assert_nil HTTPError.new("boom").status
    end

    def test_defaults
      client = Client.new("#{API_URL}/")

      assert_equal Client::MAX_RETRIES, client.max_retries
      assert_in_delta Client::BACKOFF, client.backoff
      assert_equal "#{API_URL}/", client.base_url
    end
  end
end
