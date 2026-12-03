# frozen_string_literal: true

module RickAndMorty
  # The /location resource.
  class Location < Endpoint
    FILTERS = %i[name type dimension].freeze
  end
end
