defmodule ErlangOrchestrator.Resources.Run do
  @moduledoc "One loop or actor run assembled from trace events."

  use ErlangOrchestrator.Resources.BaseResource, table: "runs"

  attributes do
    attribute :run_id, :string, allow_nil?: false, public?: true
    attribute :loop_id, :string, public?: true
    attribute :trace_id, :string, public?: true
    attribute :status, :string, default: "unknown", public?: true
    attribute :started_at, :utc_datetime_usec, public?: true
    attribute :ended_at, :utc_datetime_usec, public?: true
  end

  identities do
    identity :unique_run_id, [:run_id]
  end
end
