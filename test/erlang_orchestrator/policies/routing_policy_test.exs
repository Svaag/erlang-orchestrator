defmodule ErlangOrchestrator.PoliciesRoutingPolicyTest do
  use ExUnit.Case, async: true

  alias ErlangOrchestrator.Contracts.Signal
  alias ErlangOrchestrator.Policies.RoutingPolicy

  test "routes low-risk NOC work to engineering candidate queue" do
    {:ok, signal} =
      Signal.normalize(%{
        "type" => "noc.finding",
        "source" => "noc",
        "subject" => %{"case_id" => "case_1"},
        "risk_tier" => 1,
        "payload" => %{"summary" => "docs/runbook follow-up"}
      })

    decision = RoutingPolicy.decide(signal)
    assert decision.routing_decision == "allow_candidate"
    assert decision.target_loop == "engineering"
  end

  test "fails closed for production routing work" do
    {:ok, signal} =
      Signal.normalize(%{
        "type" => "change.requested",
        "source" => "human",
        "subject" => %{"change_id" => "chg_1"},
        "risk_tier" => 1,
        "payload" => %{"summary" => "BGP route-map update"}
      })

    decision = RoutingPolicy.decide(signal)
    assert decision.routing_decision == "needs_human"
    assert decision.risk_tier == 3
  end
end
