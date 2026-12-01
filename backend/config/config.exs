# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :sertantai_legal,
  ecto_repos: [SertantaiLegal.Repo],
  ash_domains: [SertantaiLegal.Api],
  generators: [timestamp_type: :utc_datetime]

# Ash 3.38 requires the string length count be named. :mixed keeps the
# behaviour legal had before the upgrade (graphemes in Elixir, the data
# layer's own count in atomic updates), so the upgrade changes no validation.
config :ash, default_string_length_count: :mixed

# The families whose labels come from the change vocabulary (CV-06,
# `ChangeVocabulary.LabelSwitch`): every other law keeps the change
# register's. Set when a family's switch-over is applied, with Jason's
# approval of its dry run (`mix lat.label_switch`). OH&S applied 2026-11-02
# (Jason: "Apply"); Maritime Safety 2026-11-07 (Jason: "Apply"); Environmental
# Protection 2026-11-12; the Fire and OH&S round's five 2026-11-17 (Jason: "Go"); the Waste,
# Water and Climate round's six 2026-12-01 (Jason: "Go"). A family is
# matched by its exact name, the register's display marker dropped
# (`LabelSwitch.family_in?/2`).
config :sertantai_legal,
  label_families: [
    "OH&S: Occupational / Personal Safety",
    "TRANSPORT: Maritime Safety",
    "ENVIRONMENTAL PROTECTION",
    "FIRE",
    "FIRE: Dangerous and Explosive Substances",
    "OH&S: Gas & Electrical Safety",
    "OH&S: Mines & Quarries",
    "OH&S: Offshore Safety",
    "WASTE",
    "WATER & WASTEWATER",
    "CLIMATE CHANGE",
    "POLLUTION",
    "AIR QUALITY",
    "NOISE"
  ]

# Configures the endpoint
config :sertantai_legal, SertantaiLegalWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: SertantaiLegalWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: SertantaiLegal.PubSub,
  live_view: [signing_salt: "xjXQzhFq"]

# Configures Elixir's Logger
config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Oban job queue
config :sertantai_legal, Oban,
  repo: SertantaiLegal.Repo,
  queues: [default: 10, sync: 2],
  plugins: [
    {Oban.Plugins.Pruner, max_age: 7 * 24 * 60 * 60},
    {Oban.Plugins.Lifeline, rescue_after: :timer.minutes(30)}
  ]

# Error tracking (GlitchTip, Sentry-compatible; hub devkit errors/). Nothing is
# sent without a DSN (runtime.exs, prod only). Every report's text loses email-
# and JWT-shaped strings before it leaves (fleet master Sertantai.ErrorTracking).
config :sentry,
  release: Mix.Project.config()[:version],
  before_send: {Sertantai.ErrorTracking, :before_send},
  integrations: [oban: [capture_errors: true]]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
