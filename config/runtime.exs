import Config

database_url =
  System.get_env("DATABASE_URL") ||
    "ecto://postgres:postgres@localhost/erlang_orchestrator_#{config_env()}"

config :erlang_orchestrator, ErlangOrchestrator.Repo,
  url: database_url,
  pool_size: String.to_integer(System.get_env("POOL_SIZE", "10"))

config :erlang_orchestrator, :ports,
  noc_base_url: System.get_env("NOC_BASE_URL", ""),
  noc_loop_console_secret: System.get_env("NOC_LOOP_CONSOLE_SECRET", ""),
  engineering_workspace: System.get_env("ENGINEERING_WORKSPACE", ""),
  knowledge_mcp_url: System.get_env("KNOWLEDGE_MCP_URL", "")
