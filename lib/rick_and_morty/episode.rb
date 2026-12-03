# frozen_string_literal: true

module RickAndMorty
  # The /episode resource.
  class Episode < Endpoint
    FILTERS = %i[name episode].freeze
  end
end
