# frozen_string_literal: true

require "test_helper"

class RickAndMortyTest < Minitest::Test
  def test_that_it_has_a_version_number
    refute_nil ::RickAndMorty::VERSION
  end

  def test_episodes_fetches_every_page_in_order
    episodes = VCR.use_cassette("episodes_all") { RickAndMorty.episodes }

    assert_equal 51, episodes.size
    assert_equal((1..51).to_a, episodes.map { |episode| episode[:id] })
    assert_equal "Pilot", episodes.first[:name]
  end

  def test_episodes_with_a_single_page_of_results
    episodes = VCR.use_cassette("episodes_s01e01") { RickAndMorty.episodes(episode: "S01E01") }

    assert_equal(["Pilot"], episodes.map { |episode| episode[:name] })
  end

  def test_characters_with_filters_and_no_matches
    characters = VCR.use_cassette("characters_no_match") { RickAndMorty.characters(name: "zzzz") }

    assert_equal [], characters
  end

  def test_characters_with_filters
    characters = VCR.use_cassette("characters_rick_alive") { RickAndMorty.characters(name: "rick", status: "alive") }

    assert_equal 29, characters.size
    assert(characters.all? { |character| character[:name].match?(/rick/i) && character[:status] == "Alive" })
  end

  def test_character
    character = VCR.use_cassette("character_1") { RickAndMorty.character(1) }

    assert_equal "Rick Sanchez", character[:name]
    assert_equal "Earth (C-137)", character.dig(:origin, :name)
  end

  def test_multiple_characters
    characters = VCR.use_cassette("characters_1_2") { RickAndMorty.character([1, 2]) }

    assert_equal(["Rick Sanchez", "Morty Smith"], characters.map { |character| character[:name] })
  end

  def test_missing_character_raises_not_found
    error = VCR.use_cassette("character_999999") do
      assert_raises(RickAndMorty::NotFoundError) { RickAndMorty.character(999_999) }
    end

    assert_equal 404, error.status
    assert_equal "[404] Character not found", error.message
  end

  def test_location
    location = VCR.use_cassette("location_1") { RickAndMorty.location(1) }

    assert_equal "Earth (C-137)", location[:name]
  end

  def test_locations
    stub_request(:get, "#{API_URL}/location")
      .to_return(body: json_body(info: { pages: 1 }, results: [{ id: 1, name: "Earth (C-137)" }]))

    assert_equal(["Earth (C-137)"], RickAndMorty.locations.map { |location| location[:name] })
  end

  def test_episode
    episode = VCR.use_cassette("episode_1") { RickAndMorty.episode(1) }

    assert_equal "S01E01", episode[:episode]
  end
end
