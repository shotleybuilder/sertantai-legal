# Exclude :live tests by default (they make external HTTP calls)
# Run with: mix test --include live
# :pending — cases a later session turns green (e.g. LAT refactor fixtures): mix test --only pending
# :clml_store — reads the local CLML store (data/cache/clml, gitignored): the
# checked making-laws rows, read stamps, store inputs. Out of the default run
# (Devkit: streamline testing, 2026-12-02): they check a step's reading of the
# corpus, not the code a push changes, and took ~40% of the suite. Run them
# with `mix test.store`, by a step session that needs them.
# :frozen_run — a frozen scoring run (extent census run-07, extent shapes
# run-03) reproduced byte for byte: a third of the remaining test time for 32
# tests. Run with `mix test.frozen`.
ExUnit.start(exclude: [:live, :pending, :clml_store, :frozen_run])
Ecto.Adapters.SQL.Sandbox.mode(SertantaiLegal.Repo, :manual)
