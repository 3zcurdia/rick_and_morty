# frozen_string_literal: true

require "test_helper"

module RickAndMorty
  class AsyncStreamTest < Minitest::Test
    def test_map_preserves_order
      result = AsyncStream.new(1..10, concurrency: 3).map do |n|
        sleep(rand / 1000)
        n * 2
      end

      assert_equal (1..10).map { |n| n * 2 }, result
    end

    def test_never_exceeds_concurrency
      running = 0
      peak = 0
      mutex = Mutex.new

      AsyncStream.new(1..12, concurrency: 3).map do
        mutex.synchronize { peak = [peak, running += 1].max }
        sleep 0.005
        mutex.synchronize { running -= 1 }
      end

      assert_operator peak, :<=, 3
    end

    def test_empty_collection
      assert_equal([], AsyncStream.new(2..1).map { flunk })
      assert_equal([], AsyncStream.new([]).flat_map { flunk })
    end

    def test_flat_map_and_sum
      stream = AsyncStream.new([1, 2, 3])

      assert_equal([1, 1, 2, 2, 3, 3], stream.flat_map { |n| [n, n] })
      assert_equal(12, stream.sum { |n| n * 2 })
      assert_equal %w[a b], AsyncStream.new(%w[a b]).sum([]) { |s| [s] }
    end

    def test_reraises_the_first_error_and_stops_pending_work
      calls = Queue.new

      error = assert_raises(RuntimeError) do
        AsyncStream.new(1..100, concurrency: 1).map do |n|
          calls << n
          raise "boom #{n}" if n == 2
        end
      end

      assert_equal "boom 2", error.message
      assert_equal 2, calls.size
    end

    def test_rejects_invalid_concurrency
      assert_raises(ArgumentError) { AsyncStream.new([1], concurrency: 0) }
      assert_equal AsyncStream::DEFAULT_CONCURRENCY, AsyncStream.new([1]).concurrency
    end
  end
end
