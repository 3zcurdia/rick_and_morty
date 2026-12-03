# frozen_string_literal: true

require "test_helper"

module RickAndMorty
  class EndpointTest < Minitest::Test
    def test_unknown_filters_raise_argument_error
      error = assert_raises(ArgumentError) { Character.new.all(dimension: "C-137") }

      assert_match(/unknown filter\(s\) :dimension for character/, error.message)
      assert_match(/:name, :status, :species, :type, :gender/, error.message)
    end

    def test_each_resource_declares_its_filters
      assert_equal %i[name status species type gender], Character::FILTERS
      assert_equal %i[name type dimension], Location::FILTERS
      assert_equal %i[name episode], Episode::FILTERS
    end

    def test_list_returns_one_page
      stub_request(:get, "#{API_URL}/location?page=2&dimension=Dimension%20C-137")
        .to_return(body: json_body(info: { pages: 2 }, results: [{ id: 21 }]))

      assert_equal [{ id: 21 }], Location.new.list(2, dimension: "Dimension C-137")
    end

    def test_list_returns_empty_array_past_the_last_page
      stub_request(:get, "#{API_URL}/episode?page=99").to_return(status: 404, body: json_body(error: "nothing"))

      assert_equal [], Episode.new.list(99)
    end

    def test_find_rejects_non_integer_ids
      assert_raises(ArgumentError) { Character.new.find("1/../location") }
      assert_raises(ArgumentError) { Character.new.find([1, "two"]) }
    end

    def test_find_with_empty_array
      assert_equal [], Character.new.find([])
    end

    def test_find_with_single_element_array_returns_an_array
      stub_request(:get, "#{API_URL}/character/7").to_return(body: json_body(id: 7))

      assert_equal [{ id: 7 }], Character.new.find(["7"])
    end

    def test_all_uses_the_configured_concurrency
      stub_request(:get, "#{API_URL}/episode").to_return(body: json_body(info: { pages: 3 }, results: [{ id: 1 }]))
      stub_request(:get, "#{API_URL}/episode?page=2").to_return(body: json_body(results: [{ id: 2 }]))
      stub_request(:get, "#{API_URL}/episode?page=3").to_return(body: json_body(results: [{ id: 3 }]))

      endpoint = Episode.new(concurrency: 1)

      assert_equal 1, endpoint.concurrency
      assert_equal [{ id: 1 }, { id: 2 }, { id: 3 }], endpoint.all
    end

    def test_accepts_a_custom_client
      client = Client.new("https://example.test/api/")
      stub_request(:get, "https://example.test/api/episode/1").to_return(body: json_body(id: 1))

      assert_equal({ id: 1 }, Episode.new(client:).find(1))
    end
  end
end
