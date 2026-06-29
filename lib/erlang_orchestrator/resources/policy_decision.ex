defmodule ErlangOrchestrator.Resources.PolicyDecision do
  @moduledoc "Policy gate result separate from LLM-generated conclusions."

  use ErlangOrchestrator.Resources.BaseResource, table: "policy_decisions"

  attributes do
    attribute :policy_decision_id, :string, allow_nil?: false, public?: true
    attribute :policy_ref, :string, allow_nil?: false, public?: true
    attribute :target_type, :string, public?: true
    attribute :target_id, :string, public?: true
    attribute :result, :string, allow_nil?: false, public?: true
    attribute :reasons, {:array, :string}, default: [], public?: true
  end

  identities do
    identity :unique_policy_decision_id, [:policy_decision_id]
  end
end
