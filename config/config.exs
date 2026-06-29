import Config

config :erlang_orchestrator,
  ash_domains: [ErlangOrchestrator.Resources],
  ecto_repos: [ErlangOrchestrator.Repo]

config :erlang_orchestrator, ErlangOrchestrator.Repo,
  migration_primary_key: [name: :id, type: :binary_id],
  migration_foreign_key: [type: :binary_id]

config :erlang_orchestrator, ErlangOrchestratorWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: ErlangOrchestratorWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: ErlangOrchestrator.PubSub,
  live_view: [signing_salt: "agentops"]

config :erlang_orchestrator, Oban,
  repo: ErlangOrchestrator.Repo,
  plugins: [Oban.Plugins.Pruner],
  queues: [
    signals: 10,
    traces: 10,
    policy: 5,
    legacy_loops: 2,
    handoffs: 5,
    verification: 5,
    learning: 2
  ]

config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id, :trace_id, :run_id, :signal_id]

import_config "#{config_env()}.exs"
