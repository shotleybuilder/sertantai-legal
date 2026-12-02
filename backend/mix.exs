defmodule SertantaiLegal.MixProject do
  use Mix.Project

  def project do
    [
      app: :sertantai_legal,
      version: "0.1.0",
      elixir: "~> 1.14",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      dialyzer: dialyzer(),
      docs: docs()
    ]
  end

  # `mix test.store` runs in the test env, as `mix test` does
  def cli, do: [preferred_envs: ["test.store": :test, "test.frozen": :test]]

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {SertantaiLegal.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:usage_rules, "~> 0.1", only: [:dev]},
      {:tidewave, "~> 0.6", only: [:dev]},
      {:yaml_elixir, "~> 2.11"},
      {:phoenix, "~> 1.8.17"},
      {:phoenix_ecto, "~> 4.5"},
      {:ecto_sql, "~> 3.14"},
      {:postgrex, ">= 0.0.0"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 0.26"},
      {:jason, "~> 1.2"},
      {:dns_cluster, "~> 0.1.1"},
      {:bandit, "~> 1.5"},
      {:corsica, "~> 2.1"},

      # Job queue
      {:oban, "~> 2.18"},

      # Ash Framework
      {:ash, "~> 3.38"},
      {:ash_postgres, "~> 2.16"},
      {:ash_phoenix, "~> 2.0"},
      {:ash_json_api, "~> 1.0"},

      # SAT solver for Ash policy checking
      {:picosat_elixir, "~> 0.2"},

      # JWT validation
      {:jose, "~> 1.11.13"},

      # CSV parsing (for data import scripts)
      {:nimble_csv, "~> 1.2"},

      # Zenoh P2P mesh — publish LRT/LAT/amendments to fractalaw
      {:zenohex, "~> 0.7.2"},

      # Arrow IPC decoding for Zenoh taxa subscriber (wraps Polars)
      {:explorer, "~> 0.12"},

      # PDF extraction for second-tier source parsing (ACoPs, JSPs, standards)
      # NIF-based — no musl/alpine precompile available, excluded from prod
      {:extractous_ex, "~> 0.2", only: [:dev, :test]},
      {:pdf_elixide, "~> 0.5", only: [:dev, :test]},

      # Override: rustler is optional in explorer/zenohex/pdf_elixide (all precompiled)
      # but they pin incompatible versions. Since none compile from source, any version works.
      {:rustler, "~> 0.38", optional: true, override: true},

      # Scraper dependencies
      {:req, "~> 0.7.5"},
      {:floki, "~> 0.36"},
      {:sweet_xml, "~> 0.7"},

      # Error tracking to GlitchTip (hub devkit errors/; dormant until SENTRY_DSN is set)
      {:sentry, "~> 13.5"},
      {:bypass, "~> 2.1", only: :test},

      # Dev/Test Tools
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:mix_audit, "~> 2.1", only: [:dev, :test], runtime: false},
      {:sobelow, "~> 0.13", only: [:dev, :test], runtime: false},
      {:ex_doc, "~> 0.35", only: :dev, runtime: false}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "ash.setup"],
      "ash.setup": ["ash_postgres.create", "ash.migrate", "run priv/repo/seeds.exs"],
      "ash.reset": ["ash_postgres.drop", "ash.setup"],
      test: ["ash_postgres.create --quiet", "ash.migrate --quiet", "test"],
      # the store-reading tests, out of the default run (test/test_helper.exs)
      "test.store": ["test --only clml_store"],
      # the frozen scoring runs reproduced byte for byte, likewise out
      "test.frozen": ["test --only frozen_run"]
    ]
  end

  # ExDoc configuration
  defp docs do
    [
      main: "SertantaiLegal",
      extras: [],
      groups_for_modules: [
        "Taxa Pipeline": [
          SertantaiLegal.Scraper.TaxaParser,
          SertantaiLegal.Legal.Taxa.DutyType,
          SertantaiLegal.Legal.Taxa.DutyTypeLib,
          SertantaiLegal.Legal.Taxa.DutyActor,
          SertantaiLegal.Legal.Taxa.ActorLib,
          SertantaiLegal.Legal.Taxa.ActorDefinitions,
          SertantaiLegal.Legal.Taxa.Popimar,
          SertantaiLegal.Legal.Taxa.PopimarLib,
          SertantaiLegal.Legal.Taxa.PurposeClassifier,
          SertantaiLegal.Legal.Taxa.TaxaFormatter,
          SertantaiLegal.Legal.Taxa.TextCleaner,
          SertantaiLegal.Legal.Taxa.ClauseRefiner,
          SertantaiLegal.Legal.Taxa.RegexClauseConfidence
        ],
        "Taxa Definitions": [
          SertantaiLegal.Legal.Taxa.DutyTypeDefnGoverned,
          SertantaiLegal.Legal.Taxa.DutyTypeDefnGovernment,
          SertantaiLegal.Legal.Taxa.DutyTypeDefnGovernmentV2
        ],
        "Making Detection": [
          SertantaiLegal.Legal.Taxa.MakingDetector,
          SertantaiLegal.Legal.Taxa.MakingDetectorSignals
        ],
        "LAT Parser": [
          SertantaiLegal.Scraper.LatParser,
          SertantaiLegal.Scraper.LatPersister,
          SertantaiLegal.Scraper.LatReparser,
          SertantaiLegal.Scraper.CommentaryParser,
          SertantaiLegal.Scraper.CommentaryPersister
        ]
      ]
    ]
  end

  # Dialyzer configuration
  defp dialyzer do
    [
      plt_file: {:no_warn, "priv/plts/dialyzer.plt"},
      plt_add_apps: [:mix, :ex_unit],
      flags: [:error_handling],
      ignore_warnings: ".dialyzer_ignore.exs"
    ]
  end
end
