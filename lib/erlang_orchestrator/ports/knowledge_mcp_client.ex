defmodule ErlangOrchestrator.Ports.KnowledgeMCPClient do
  @moduledoc "Compatibility boundary for the current Knowledge MCP/context-pack service."

  def configured? do
    url = Application.get_env(:erlang_orchestrator, :ports, [])[:knowledge_mcp_url]
    is_binary(url) and url != ""
  end
end
