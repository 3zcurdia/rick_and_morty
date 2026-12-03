# AGENTS.md

## Project
- Ruby gem (`rick_and_morty`) wrapping The Rick and Morty API (`https://rickandmortyapi.com/api/`).
- Entry point: `lib/rick_and_morty.rb`; version in `lib/rick_and_morty/version.rb`.
- No runtime dependencies (stdlib `net/http`, `json`, `uri`). Tests: Minitest + WebMock + VCR.

## Commands
- Setup: `bin/setup` (runs `bundle install`).
- Tests and lint: `bundle exec rake` (default task runs `test` and `rubocop`).
- Single test file: `bundle exec rake test TEST=test/rick_and_morty/client_test.rb`.
- Console: `bin/console` (IRB).

## Architecture
- `Endpoint` implements `all`, `list` and `find`; `Character`, `Location` and `Episode` subclass it and only declare `FILTERS`. The path comes from the class name.
- `Client` does GET requests, maps statuses to errors (`ERROR_CLASSES`) and retries `429` with backoff. `sleeper:` is injectable for tests.
- `AsyncStream` is an ordered, bounded thread pool used by `Endpoint#all` for pages 2..N.
- Errors live in `lib/rick_and_morty/errors.rb` and inherit from `RickAndMorty::Error`.

## Conventions & Gotchas
- Files are `# frozen_string_literal: true`; double-quoted strings (RuboCop enforced).
- CI (`.github/workflows/ruby.yml`) runs tests, RuboCop and `gem build` on Ruby 3.3, 3.4 and 4.0.
- SimpleCov enforces 100% line coverage; keep it there.
- The API rate-limits aggressively: keep default concurrency low and never record cassettes for `RickAndMorty.characters` (42 pages). Use `stub_request` for multi-page logic.
- The API returns `404` for filters with no matches; `Endpoint` turns that into `[]`.
- Gem packaging is git-based (`git ls-files`); new files must be tracked to be included in the gem.
