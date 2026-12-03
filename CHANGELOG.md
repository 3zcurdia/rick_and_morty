# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-02

### Added

- Filters for `characters`, `locations` and `episodes` (and `Endpoint#all` /
  `#list`). Unknown filters raise `ArgumentError`.
- `character`, `location` and `episode` accept an Array of ids and return an
  Array of records.
- Rate-limited (`429`) requests are retried with exponential backoff or the
  `Retry-After` delay. `RickAndMorty::RateLimitError` is raised once retries are
  exhausted.
- `RickAndMorty::HTTPError` (with `#status`) as the parent of `ClientError`,
  `ServerError`, and the new `NotFoundError` and `RateLimitError`. Error
  messages include the API's error text.
- Connection timeouts, `Accept: application/json` and a
  `rick_and_morty-ruby/<version>` User-Agent.
- Endpoints accept `client:` and `concurrency:` options.
- Test suite (Minitest, WebMock and VCR) with 100% line and branch coverage.
- README with usage documentation.
- GitHub Actions CI for Ruby 3.3, 3.4 and 4.0, plus Dependabot for Bundler and
  GitHub Actions.

### Changed

- **Breaking:** requires Ruby 3.3 or newer.
- **Breaking:** `all` returns `[]` when a filter matches nothing (the API
  answers `404`), and `list` returns `[]` past the last page.
- **Breaking:** an invalid JSON body raises `RickAndMorty::Error` (was `nil`),
  and unexpected statuses such as redirects raise `RickAndMorty::HTTPError`
  (was `nil`).
- **Breaking:** ids passed to `find` must be integers (or integer strings).
- `all` fetches pages with a bounded thread pool (2 threads by default)
  instead of one thread per page. Results are concatenated once instead of
  with repeated `Array#+`.
- `AsyncStream#sum` behaves like `Enumerable#sum` (returns the initial value
  for empty collections); `AsyncStream#flat_map` was added.
- HTTPS is enabled based on the URL scheme instead of always.
- Development dependencies moved to the `Gemfile`; gem metadata now includes
  the changelog and bug tracker URLs.

### Fixed

- `all` raised `TypeError` when the results fit in a single page, for example
  `Episode.new.all` filtered to one episode.
- `all` spawned one thread and connection per page (41 for characters), which
  can exceed the API rate limit and fail with `ClientError` (`429`).

## [0.1.0] - 2021-12-02

- Initial release.
