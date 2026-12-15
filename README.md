# Code Samples

[![Checks](https://github.com/sumoward/Code-samples/actions/workflows/checks.yml/badge.svg)](https://github.com/sumoward/Code-samples/actions/workflows/checks.yml)

Brian Ward's computer science master's coursework, refreshed as standalone examples.
No package installation or service credentials are needed once the language tools are installed.

## Build and test

With GNU Make, a C11 compiler, a C++17 compiler, JDK 17+, Python 3.10+, and PHP
8.1+ CLI:

```sh
make test
```

`make lint` compiles the native and Java code with warnings treated as errors and
checks Python and PHP syntax. The automated tests run without contacting external
services. They check the SQL seed data and winner relationships in SQLite; they do
not validate the Oracle-specific commands or `CUBE` query.

## Run the examples

| Example | Command or entry point |
| --- | --- |
| Java array and linked LIFO stacks | `java -cp build StackTest` after building. Both implement `Stack<E>`; the array stack has a fixed capacity. |
| C++ aircraft maintenance scheduler | `./build/program19 jobs.list`. Input is one `aircraft-id required-level duration` triple of positive integers per line. Assigns each job to the earliest available qualified crew (levels 1–3), breaking ties by crew order. This is an offline simulation, not an aircraft scraper. |
| C++ queue/stack string reversal | `printf 'hello world\n' \| ./build/reversestring`. Reverses one line byte by byte; use ASCII, not multibyte UTF-8. |
| C classical ciphers | `./build/encrypt e LEMON < plain.txt > encoded.txt` and `./build/encrypt d LEMON < encoded.txt > decoded.txt`. Use `caesar` instead of a keyword for a fixed shift of four. Use different input and output files. |
| Python hyperlink extraction | `python3 links.py https://example.com/`. Emits one JSON object per HTTP(S) link, resolves relative URLs against the fetched URL, and limits HTML responses to 2 MiB. Use it only on pages you are authorized to fetch; it is a CLI, not a public fetch endpoint. |
| Python row-wise CSV normalization | `python3 zeromean.py data.csv > normalized.csv`. Reads a headerless UTF-8 CSV of finite numbers and outputs each row's z-scores using population standard deviation. Constant rows produce zeros; empty lines are skipped. |
| PHP search ranking and evaluation | `php tests/search_test.php` runs the offline example. Pass ranked lists of `['url' => ..., 'title' => ...]` records to `aggregateSearchResults()` and URL lists to `SearchEvaluation::evaluate()`. |
| Oracle amateur theater schema | From SQL*Plus or SQLcl, run `@projectSQLrevised.sql` against a fresh disposable schema with table and view privileges. Creates fixtures and runs example queries; it is not a migration or an idempotent setup script. |

The C ciphers are teaching examples, **not secure encryption**. They preserve
nonletters and do not read the previous program's broken multi-transform format.
Do not use them to protect data.

## Historical PHP integrations

The old Daft.ie SOAP connector and remote metasearch, clustering, and HTML
rendering pipelines are not deployed or supported. Their clients referenced
legacy providers and plaintext endpoints, relied on missing dependencies, and
contained embedded credentials. Do not reuse historical credentials; revoke or
rotate them if they are still valid. Removing code from the current tree does
not remove it from Git history.

There is no repository-wide license grant. The historical Daft connector
identified its own license as [PHP License 3.01](https://www.php.net/license/3_01.txt).

## Documentation

- [Wiki](https://github.com/sumoward/Code-samples/wiki) — project notes and AI lessons learned.
- [Contributing](CONTRIBUTING.md)
- [Security](SECURITY.md)
- [Code of Conduct](CODE_OF_CONDUCT.md)
- Licence: no repository-wide licence grant — see the licence note above in this README.
