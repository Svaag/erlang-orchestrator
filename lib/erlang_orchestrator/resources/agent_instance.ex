defmodule ErlangOrchestrator.Resources.AgentInstance do
  @moduledoc "One supervised actor instance keyed by business object."

  use ErlangOrchestrator.Resources.BaseResource, table: "agent_instances"

  attributes do
    attribute :agent_id, :string, allow_nil?: false, public?: true
    attribute :agent_kind, :string, allow_nil?: false, public?: true
    attribute :subject_id, :string, allow_nil?: false, public?: true
    attribute :status, :string, default: "idle", public?: true
  end

  identities do
    identity :unique_agent_id, [:agent_id]
  end
end
