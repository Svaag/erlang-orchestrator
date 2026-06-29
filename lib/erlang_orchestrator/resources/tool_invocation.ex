defmodule ErlangOrchestrator.Resources.ToolInvocation do
  @moduledoc "Tool/MCP invocation audit envelope."

  use ErlangOrchestrator.Resources.BaseResource, table: "tool_invocations"

  attributes do
    attribute :invocation_id, :string, allow_nil?: false, public?: true
    attribute :tool, :string, allow_nil?: false, public?: true
    attribute :risk_tier, :string, default: "read_only", public?: true
    attribute :status, :string, default: "pending", public?: true
    attribute :target_id, :string, public?: true
  end

  identities do
    identity :unique_invocation_id, [:invocation_id]
  end
end
