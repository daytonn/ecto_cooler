# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

EctoCooler is an Elixir library (Hex package) that eliminates boilerplate CRUD functions in Phoenix contexts and Elixir modules. It provides a macro-based DSL to automatically generate standardized data access functions for Ecto schemas.

## Common Commands

| Command | Purpose |
|---|---|
| `mix deps.get` | Install dependencies |
| `mix test` | Run all tests (auto-creates DB and runs migrations first) |
| `mix test path/to/test.exs` | Run a single test file |
| `mix test path/to/test.exs:42` | Run a single test at a specific line |
| `mix format` | Format code |
| `mix format --check-formatted` | Check formatting (CI uses this) |

**Prerequisites:** PostgreSQL must be running. Use `docker-compose up -d` to start it. The `mix test` alias handles `ecto.create` and `ecto.migrate` automatically.

## Architecture

**Macro expansion flow:**
1. `use EctoCooler` imports the `using_repo/2` macro
2. `using_repo(Repo)` registers `@repo` and `@resources` module attributes, imports `resource/1,2`
3. `resource(Schema, options)` calls `OptionParser` to determine which functions to generate, then defines each function backed by `ResourceFunctions`
4. Each generated function delegates to `ResourceFunctions` (e.g., `ResourceFunctions.all/3`, `ResourceFunctions.get/4`) and gets auto-generated `@doc` and `@spec`

**Key modules:**
- `EctoCooler` (`lib/ecto_cooler.ex`) — Main module with `__using__`, `using_repo`, and `resource` macros
- `EctoCooler.ResourceFunctions` (`lib/resource_functions.ex`) — Core CRUD implementations wrapping `Ecto.Repo` calls
- `EctoCooler.Docs` (`lib/docs.ex`) — Documentation text for each generated function
- `EctoCooler.OptionParser` (`lib/option_parser.ex`) — Parses resource options (`only`, `except`, `suffix`, presets like `:read`/`:read_write`)
- `EctoCooler.Helpers` (`lib/helpers.ex`) — Utilities (schema naming, pluralization via `Drops.Inflector`)
- `lib/mix/tasks/ecto_cooler/` — Mix tasks for code generation (`ectc.gen.repo`, `ectc.gen.schema`, `ectc.gen.migration`)
- `lib/templates/` — EEx templates used by the mix tasks

This is a library, not an application — no supervision tree in production.

## Testing Patterns

- Integration tests use `EctoCooler.RepoCase` (wraps each test in a DB transaction via `Ecto.Adapters.SQL.Sandbox`)
- Unit tests (e.g., `option_parser_test.exs`, `helpers_test.exs`) use plain `ExUnit.Case`
- Each test file defines its own context module at the top to configure specific resource options under test
- Test schema is `EctoCooler.TestSchema.Person` (table: `people`) with fields: `first_name`, `last_name`, `age`
- `test/support/` is only compiled in the test environment (`elixirc_paths` in `mix.exs`)

## Commit Conventions

Uses **Conventional Commits 1.0.0**: `type(optional scope): description`

Types: `feat`, `fix`, `chore`, `docs`, `refactor`, `perf`, `test`, etc.

## Release Workflow

Branch name prefixes determine version bumps on merge to `main`:
- `major/` or `breaking/` — major version bump
- `minor/` or `feature/` — minor version bump
- `patch/`, `fix/`, `bugfix/`, `hotfix/` — patch version bump
- No conventional prefix — no release triggered

GitHub Actions handles version bumping, changelog updates, git tagging, and Hex.pm publishing automatically.
