# frozen_string_literal: true

module RickAndMorty
  # Maps over a collection using a bounded pool of threads, preserving order.
  # Intended for I/O-bound work such as fetching pages concurrently.
  class AsyncStream
    DEFAULT_CONCURRENCY = 2

    attr_reader :concurrency

    def initialize(enumerable, concurrency: DEFAULT_CONCURRENCY)
      raise ArgumentError, "concurrency must be positive" unless concurrency.to_i.positive?

      @enumerable = enumerable
      @concurrency = concurrency.to_i
    end

    # Returns the results of the block for every item, in the original order.
    # The first exception raised by the block is re-raised after pending work is dropped.
    def map(&block)
      items = enumerable.to_a
      results = Array.new(items.size)
      queue = Queue.new
      items.each_with_index { |item, index| queue << [item, index] }
      queue.close

      workers = Array.new([concurrency, items.size].min) { spawn_worker(queue, results, &block) }
      workers.each(&:join)
      results
    end

    def flat_map(&)
      map(&).flatten(1)
    end

    def sum(init = 0, &)
      map(&).sum(init)
    end

    private

    attr_reader :enumerable

    def spawn_worker(queue, results)
      Thread.new do
        Thread.current.report_on_exception = false
        while (job = queue.pop)
          item, index = job
          results[index] = yield(item)
        end
      rescue StandardError
        queue.clear
        raise
      end
    end
  end
end
