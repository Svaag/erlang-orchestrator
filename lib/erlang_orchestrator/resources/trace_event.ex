defmodule ErlangOrchestrator.Resources.TraceEvent do
  @moduledoc "Stored agent-core compatible execution trace event."

  use ErlangOrchestrator.Resources.BaseResource, table: "trace_events"

  attributes do
    attribute :event_id, :string, allow_nil?: false, public?: true
    attribute :event_type, :string, allow_nil?: false, public?: true
    attribute :summary, :string, default: "", public?: true
    attribute :run_id, :string, public?: true
    attribute :trace_id, :string, public?: true
    attribute :graph_id, :string, public?: true
    attribute :node_id, :string, public?: true
    attribute :agent_role, :string, public?: true
    attribute :case_id, :string, public?: true
    attribute :handoff_id, :string, public?: true
    attribute :change_id, :string, public?: true
    attribute :repository, :string, public?: true
    attribute :cost, :map, default: %{}, public?: true
    attribute :timestamp, :utc_datetime_usec, allow_nil?: false, public?: true
  end

  identities do
    identity :unique_event_id, [:event_id]
  end
end
