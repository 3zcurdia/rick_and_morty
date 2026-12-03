# frozen_string_literal: true

require_relative "rick_and_morty/version"
require_relative "rick_and_morty/errors"
require_relative "rick_and_morty/async_stream"
require_relative "rick_and_morty/client"
require_relative "rick_and_morty/endpoint"
require_relative "rick_and_morty/character"
require_relative "rick_and_morty/location"
require_relative "rick_and_morty/episode"

# Ruby client for The Rick and Morty API (https://rickandmortyapi.com).
module RickAndMorty
  # All characters, optionally filtered by name, status, species, type or gender.
  def self.characters(**)
    Character.new.all(**)
  end

  # A character by id, or an Array of characters when given an Array of ids.
  def self.character(id)
    Character.new.find(id)
  end

  # All locations, optionally filtered by name, type or dimension.
  def self.locations(**)
    Location.new.all(**)
  end

  # A location by id, or an Array of locations when given an Array of ids.
  def self.location(id)
    Location.new.find(id)
  end

  # All episodes, optionally filtered by name or episode code (e.g. "S01E01").
  def self.episodes(**)
    Episode.new.all(**)
  end

  # An episode by id, or an Array of episodes when given an Array of ids.
  def self.episode(id)
    Episode.new.find(id)
  end
end
