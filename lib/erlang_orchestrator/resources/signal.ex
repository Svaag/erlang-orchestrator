defmodule ErlangOrchestrator.Resources.Signal do
  @moduledoc "Normalized wake event ingested by the orchestrator."

  use ErlangOrchestrator.Resources.BaseResource, table: "signals"

  attributes do
    attribute :signal_id, :string, allow_nil?: false, public?: true
    attribute :type, :string, allow_nil?: false, public?: true
    attribute :source, :string, allow_nil?: false, public?: true
    attribute :subject, :map, default: %{}, public?: true
    attribute :correlation_id, :string, public?: true
    attribute :risk_tier, :integer, default: 0, public?: true
    attribute :authority_refs, {:array, :map}, default: [], public?: true
    attribute :occurred_at, :utc_datetime_usec, allow_nil?: false, public?: true
  end

  identities do
    identity :unique_signal_id, [:signal_id]
  end
end
