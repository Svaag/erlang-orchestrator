defmodule ErlangOrchestrator.Contracts.TraceEvent do
  @moduledoc """
  Compatibility parser for current `agent-core` TraceEvent JSON.
  """

  @derive Jason.Encoder
  defstruct [
    :event_id,
    :event_type,
    :summary,
    :payload,
    :cost,
    :timestamp,
    :run_id,
    :trace_id,
    :graph_id,
    :graph_version,
    :node_id,
    :agent_role,
    :environment,
    :case_id,
    :handoff_id,
    :objective_id,
    :change_id,
    :repository,
    :pr_number,
    :commit_sha,
    :workflow_run_id,
    :parent_event_id,
    links: []
  ]

  def from_agent_core(attrs) when is_map(attrs) do
    with {:ok, timestamp} <- parse_time(Map.get(attrs, "timestamp") || Map.get(attrs, :timestamp)) do
      {:ok,
       %__MODULE__{
         event_id: text(attrs["event_id"] || attrs[:event_id] || new_id()),
         event_type: text(attrs["event_type"] || attrs[:event_type]),
         summary: text(attrs["summary"] || attrs[:summary] || ""),
         payload: map_value(attrs["payload"] || attrs[:payload]),
         cost: map_value(attrs["cost"] || attrs[:cost]),
         timestamp: timestamp,
         run_id: optional_text(attrs["run_id"] || attrs[:run_id]),
         trace_id: optional_text(attrs["trace_id"] || attrs[:trace_id]),
         graph_id: optional_text(attrs["graph_id"] || attrs[:graph_id]),
         graph_version: optional_text(attrs["graph_version"] || attrs[:graph_version]),
         node_id: optional_text(attrs["node_id"] || attrs[:node_id]),
         agent_role: optional_text(attrs["agent_role"] || attrs[:agent_role]),
         environment: optional_text(attrs["environment"] || attrs[:environment]),
         case_id: optional_text(attrs["case_id"] || attrs[:case_id]),
         handoff_id: optional_text(attrs["handoff_id"] || attrs[:handoff_id]),
         objective_id: optional_text(attrs["objective_id"] || attrs[:objective_id]),
         change_id: optional_text(attrs["change_id"] || attrs[:change_id]),
         repository: optional_text(attrs["repository"] || attrs[:repository]),
         pr_number: attrs["pr_number"] || attrs[:pr_number],
         commit_sha: optional_text(attrs["commit_sha"] || attrs[:commit_sha]),
         workflow_run_id: optional_text(attrs["workflow_run_id"] || attrs[:workflow_run_id]),
         parent_event_id: optional_text(attrs["parent_event_id"] || attrs[:parent_event_id]),
         links: list_value(attrs["links"] || attrs[:links])
       }}
    end
  end

  def from_agent_core(_attrs), do: {:error, :invalid_trace_event}

  defp parse_time(nil), do: {:ok, DateTime.utc_now()}
  defp parse_time(%DateTime{} = value), do: {:ok, value}

  defp parse_time(value) when is_binary(value) do
    case DateTime.from_iso8601(value) do
      {:ok, parsed, _offset} -> {:ok, parsed}
      _ -> {:error, :invalid_timestamp}
    end
  end

  defp parse_time(_value), do: {:error, :invalid_timestamp}

  defp text(nil), do: ""
  defp text(value), do: value |> to_string() |> String.trim()

  defp optional_text(nil), do: nil
  defp optional_text(value), do: text(value)

  defp map_value(value) when is_map(value), do: value
  defp map_value(_value), do: %{}

  defp list_value(value) when is_list(value), do: value
  defp list_value(_value), do: []

  defp new_id, do: "evt_#{System.unique_integer([:positive, :monotonic])}"
end
