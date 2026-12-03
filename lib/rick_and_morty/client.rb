# frozen_string_literal: true

require "json"
require "net/http"
require "uri"

module RickAndMorty
  # Minimal JSON HTTP client for the API.
  class Client
    OPEN_TIMEOUT = 10
    READ_TIMEOUT = 30
    MAX_RETRIES = 3
    BACKOFF = 1.0

    # Checked in order, so specific statuses must come before their families.
    ERROR_CLASSES = {
      Net::HTTPNotFound => NotFoundError,
      Net::HTTPClientError => ClientError,
      Net::HTTPServerError => ServerError
    }.freeze

    attr_reader :base_url, :max_retries, :backoff

    # max_retries: how many times a rate-limited (429) request is retried.
    # backoff: base delay in seconds, doubled on every retry unless the API sends Retry-After.
    def initialize(base_url, max_retries: MAX_RETRIES, backoff: BACKOFF, sleeper: Kernel.method(:sleep))
      @base_url = base_url
      @max_retries = max_retries
      @backoff = backoff
      @sleeper = sleeper
    end

    # Performs a GET request and returns the parsed JSON body (with Symbol keys).
    def get(path, query: {})
      uri = build_uri(path, query)
      attempt = 0
      begin
        request(uri)
      rescue RateLimitError => e
        raise if attempt >= max_retries

        attempt += 1
        @sleeper.call(e.retry_after || (backoff * (2**(attempt - 1))))
        retry
      end
    end

    private

    def request(uri)
      request = Net::HTTP::Get.new(uri)
      request["Accept"] = "application/json"
      request["User-Agent"] = "rick_and_morty-ruby/#{VERSION}"
      Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                                          open_timeout: OPEN_TIMEOUT, read_timeout: READ_TIMEOUT) do |http|
        handle(http.request(request))
      end
    end

    def handle(response)
      return parse_json(response.body) if response.is_a?(Net::HTTPSuccess)
      raise rate_limit_error(response) if response.is_a?(Net::HTTPTooManyRequests)

      error_class = ERROR_CLASSES.find { |status_class, _| response.is_a?(status_class) }&.last || HTTPError
      raise error_class.new(error_message(response), status: response.code)
    end

    def rate_limit_error(response)
      retry_after = Float(response["Retry-After"], exception: false)
      RateLimitError.new(error_message(response), retry_after:)
    end

    def error_message(response)
      parsed = begin
        JSON.parse(response.body.to_s)
      rescue JSON::ParserError
        nil
      end
      detail = parsed["error"] if parsed.is_a?(Hash)
      ["[#{response.code}]", detail || response.message].compact.join(" ")
    end

    def parse_json(content)
      JSON.parse(content, symbolize_names: true)
    rescue JSON::ParserError => e
      raise Error, "invalid JSON response: #{e.message}"
    end

    def build_uri(path, query)
      uri = URI.join(base_url, path)
      params = query.compact
      uri.query = URI.encode_www_form(params) unless params.empty?
      uri
    end
  end
end
