# frozen_string_literal: true

module RickAndMorty
  # Base class for the API resources (character, location and episode).
  class Endpoint
    BASE_URL = "https://rickandmortyapi.com/api/"
    FILTERS = [].freeze

    attr_reader :concurrency

    def initialize(client: Client.new(BASE_URL), concurrency: AsyncStream::DEFAULT_CONCURRENCY)
      @client = client
      @concurrency = concurrency
    end

    # Fetches every page of the resource, matching the optional filters.
    # Returns an empty Array when nothing matches.
    def all(**filters)
      first_page = fetch_page(nil, filters)
      return [] unless first_page

      pages = first_page.dig(:info, :pages).to_i
      first_page[:results] + AsyncStream.new(2..pages, concurrency:).flat_map { |page| list(page, **filters) }
    end

    # Fetches a single page of results (20 items per page).
    def list(page = nil, **filters)
      fetch_page(page, filters)&.fetch(:results) || []
    end

    # Finds a record by id, or an Array of records when given an Array of ids.
    def find(id)
      return client.get("#{endpoint_name}/#{Integer(id)}") unless id.is_a?(Array)
      return [] if id.empty?

      result = client.get("#{endpoint_name}/#{id.map { |item| Integer(item) }.join(",")}")
      result.is_a?(Array) ? result : [result]
    end

    private

    attr_reader :client

    def fetch_page(page, filters)
      validate_filters!(filters)
      client.get(endpoint_name, query: { page:, **filters })
    rescue NotFoundError
      nil
    end

    def validate_filters!(filters)
      unknown = filters.keys - self.class::FILTERS
      return if unknown.empty?

      raise ArgumentError, "unknown filter(s) #{unknown.map(&:inspect).join(", ")} for #{endpoint_name}; " \
                           "valid filters: #{self.class::FILTERS.map(&:inspect).join(", ")}"
    end

    def endpoint_name
      @endpoint_name ||= self.class.name.split("::").last.downcase
    end
  end
end
