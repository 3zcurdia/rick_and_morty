# frozen_string_literal: true

module RickAndMorty
  # Base class for every error raised by this gem.
  class Error < StandardError; end

  # Raised when the API answers with an unexpected HTTP status.
  class HTTPError < Error
    attr_reader :status

    def initialize(message = nil, status: nil)
      @status = status&.to_i
      super(message)
    end
  end

  # Raised on 4xx responses.
  class ClientError < HTTPError; end

  # Raised on 404 responses (unknown id).
  class NotFoundError < ClientError; end

  # Raised on 429 responses once the client has exhausted its retries.
  class RateLimitError < ClientError
    attr_reader :retry_after

    def initialize(message = nil, status: 429, retry_after: nil)
      @retry_after = retry_after
      super(message, status:)
    end
  end

  # Raised on 5xx responses.
  class ServerError < HTTPError; end
end
