import Config

config :erlang_orchestrator, ErlangOrchestratorWeb.Endpoint,
  server: true,
  http: [
    ip: {0, 0, 0, 0},
    port: String.to_integer(System.get_env("PORT", "4000"))
  ],
  secret_key_base: System.fetch_env!("SECRET_KEY_BASE")

config :logger, level: :info
