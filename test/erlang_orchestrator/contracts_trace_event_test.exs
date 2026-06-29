defmodule ErlangOrchestrator.ContractsTraceEventTest do
  use ExUnit.Case, async: true

  alias ErlangOrchestrator.Contracts.TraceEvent

  test "parses current agent-core TraceEvent JSON" do
    assert {:ok, event} =
             TraceEvent.from_agent_core(%{
               "event_id" => "evt_1",
               "event_type" => "noc_graph_summary",
               "summary" => "case investigated",
               "timestamp" => "2026-06-30T00:00:00Z",
               "graph_id" => "noc-agent",
               "run_id" => "case_1",
               "case_id" => "case_1",
               "payload" => %{"phase" => "investigation"}
             })

    assert event.event_id == "evt_1"
    assert event.graph_id == "noc-agent"
    assert event.payload["phase"] == "investigation"
  end
end
