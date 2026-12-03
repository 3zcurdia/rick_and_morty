# frozen_string_literal: true

module RickAndMorty
  # The /character resource.
  class Character < Endpoint
    FILTERS = %i[name status species type gender].freeze
  end
end
