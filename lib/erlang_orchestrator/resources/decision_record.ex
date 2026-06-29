defmodule ErlangOrchestrator.Resources.DecisionRecord do
  @moduledoc "Auditable routing decision record."

  use ErlangOrchestrator.Resources.BaseResource, table: "decision_records"

  attributes do
    attribute :decision_id, :string, allow_nil?: false, public?: true
    attribute :signal_id, :string, public?: true
    attribute :routing_decision, :string, allow_nil?: false, public?: true
    attribute :target_loop, :string, public?: true
    attribute :risk_tier, :integer, default: 0, public?: true
    attribute :reasons, {:array, :string}, default: [], public?: true
  end

  identities do
    identity :unique_decision_id, [:decision_id]
  end
end
