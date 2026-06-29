defmodule ErlangOrchestrator.Resources.Handoff do
  @moduledoc "Cross-loop handoff and verification state."

  use ErlangOrchestrator.Resources.BaseResource, table: "handoffs"

  attributes do
    attribute :handoff_id, :string, allow_nil?: false, public?: true
    attribute :case_id, :string, public?: true
    attribute :source_loop, :string, public?: true
    attribute :target_loop, :string, public?: true
    attribute :objective, :string, default: "", public?: true
    attribute :status, :string, default: "requested", public?: true
    attribute :correlation_id, :string, public?: true
  end

  identities do
    identity :unique_handoff_id, [:handoff_id]
  end
end
