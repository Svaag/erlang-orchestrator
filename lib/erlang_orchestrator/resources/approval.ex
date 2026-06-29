defmodule ErlangOrchestrator.Resources.Approval do
  @moduledoc "Human approval or rejection."

  use ErlangOrchestrator.Resources.BaseResource, table: "approvals"

  attributes do
    attribute :approval_id, :string, allow_nil?: false, public?: true
    attribute :target_type, :string, allow_nil?: false, public?: true
    attribute :target_id, :string, allow_nil?: false, public?: true
    attribute :decision, :string, allow_nil?: false, public?: true
    attribute :actor_id, :string, allow_nil?: false, public?: true
    attribute :comment, :string, default: "", public?: true
  end

  identities do
    identity :unique_approval_id, [:approval_id]
  end
end
