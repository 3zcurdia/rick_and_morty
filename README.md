# RickAndMorty

[![Ruby CI](https://github.com/3zcurdia/rick_and_morty/actions/workflows/ruby.yml/badge.svg)](https://github.com/3zcurdia/rick_and_morty/actions/workflows/ruby.yml)
[![Gem Version](https://badge.fury.io/rb/rick_and_morty.svg)](https://rubygems.org/gems/rick_and_morty)

A small, dependency-free Ruby client for
[The Rick and Morty API](https://rickandmortyapi.com): characters, locations and
episodes, with filtering and concurrent pagination.

## Requirements

Ruby 3.3 or newer (tested on 3.3, 3.4 and 4.0).

## Installation

Add this line to your application's Gemfile:

```ruby
gem "rick_and_morty"
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install rick_and_morty

## Usage

Responses are parsed into `Hash`es with `Symbol` keys.

```ruby
require "rick_and_morty"

# Single records
RickAndMorty.character(1)[:name]          # => "Rick Sanchez"
RickAndMorty.location(1)[:name]           # => "Earth (C-137)"
RickAndMorty.episode(1)[:episode]         # => "S01E01"

# Several records in one request
RickAndMorty.character([1, 2]).map { |c| c[:name] } # => ["Rick Sanchez", "Morty Smith"]

# Every record (all pages are fetched for you)
RickAndMorty.characters.size # => 826
RickAndMorty.locations
RickAndMorty.episodes

# Filtering
RickAndMorty.characters(name: "rick", status: "alive")
RickAndMorty.locations(dimension: "Dimension C-137")
RickAndMorty.episodes(episode: "S01")
RickAndMorty.characters(name: "nobody") # => []
```

Available filters:

| Resource   | Filters |
| ---------- | ------- |
| Characters | `name`, `status` (`alive`, `dead`, `unknown`), `species`, `type`, `gender` (`female`, `male`, `genderless`, `unknown`) |
| Locations  | `name`, `type`, `dimension` |
| Episodes   | `name`, `episode` (e.g. `"S01E01"` or `"S01"`) |

Unknown filters raise `ArgumentError`, because the API silently ignores them
and returns every record.

### Endpoints

The module methods are shortcuts for the endpoint classes, which also expose
single pages:

```ruby
characters = RickAndMorty::Character.new
characters.list(2)                    # page 2 (20 records per page)
characters.list(1, species: "Alien")
characters.all(gender: "female")
characters.find(1)
```

`all` fetches the first page, then the remaining pages concurrently with a
small, bounded thread pool (2 threads by default) and returns the results in
order. Configure it per endpoint:

```ruby
RickAndMorty::Character.new(concurrency: 4).all
```

### Rate limits and errors

The API rate-limits clients. Rate-limited (`429`) requests are retried up to 3
times with exponential backoff (1s, 2s, 4s), or after the delay the API sends
in `Retry-After`. You can tune this by injecting a client:

```ruby
client = RickAndMorty::Client.new(RickAndMorty::Endpoint::BASE_URL, max_retries: 5, backoff: 0.5)
RickAndMorty::Character.new(client: client).all
```

All errors inherit from `RickAndMorty::Error`. HTTP errors expose the response
`status` and include the API's error message:

| Error | When |
| ----- | ---- |
| `RickAndMorty::NotFoundError` | `404`, e.g. an unknown id |
| `RickAndMorty::RateLimitError` | `429` after all retries (`#retry_after`) |
| `RickAndMorty::ClientError` | Other `4xx` (parent of the two above) |
| `RickAndMorty::ServerError` | `5xx` |
| `RickAndMorty::HTTPError` | Any other non-2xx status (parent of all the above) |

```ruby
RickAndMorty.character(999_999)
# => raises RickAndMorty::NotFoundError, "[404] Character not found"
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then run
`bundle exec rake` to run the tests and RuboCop. You can also run `bin/console`
for an interactive prompt.

Tests replay [VCR](https://github.com/vcr/vcr) cassettes stored in
`test/fixtures/vcr_cassettes`. Delete a cassette to re-record it against the
live API.

To install this gem onto your local machine, run `bundle exec rake install`. To
release a new version, update the version number in
`lib/rick_and_morty/version.rb` and the `CHANGELOG.md`, then run
`bundle exec rake release`, which will create a git tag for the version, push
git commits and the created tag, and push the `.gem` file to
[rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at
https://github.com/3zcurdia/rick_and_morty. This project is intended to be a
safe, welcoming space for collaboration, and contributors are expected to adhere
to the [code of conduct](https://github.com/3zcurdia/rick_and_morty/blob/main/CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the
[MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the RickAndMorty project's codebases, issue trackers,
chat rooms and mailing lists is expected to follow the
[code of conduct](https://github.com/3zcurdia/rick_and_morty/blob/main/CODE_OF_CONDUCT.md).
