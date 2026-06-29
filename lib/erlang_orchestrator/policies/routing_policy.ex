defmodule ErlangOrchestrator.Policies.RoutingPolicy do
  @moduledoc """
  Deterministic fail-closed routing policy.

  LLM classification can be added later, but authorization stays a data-backed
  policy decision. This mirrors the current Reliability Governor's stance.
  """

  @sensitive_markers ~w(secret token credential private_key billing legal compliance delete truncate destroy)
  @production_markers ~w(bgp frr ospf route-map prefix-list peering transit firewall production)

  def decide(signal) do
    text = signal_text(signal)

    cond do
      contains_any?(text, @sensitive_markers) ->
        decision(signal, "needs_human", 4, ["sensitive domain requires human routing"])

      contains_any?(text, @production_markers) ->
        decision(signal, "needs_human", max(signal.risk_tier, 3), [
          "production network change requires explicit operator approval"
        ])

      signal.risk_tier <= 1 ->
        decision(signal, "allow_candidate", signal.risk_tier, [
          "low-risk work may enter candidate queue"
        ])

      true ->
        decision(signal, "needs_context", signal.risk_tier, [
          "medium-risk work requires stronger context before routing"
        ])
    end
  end

  defp decision(signal, routing_decision, risk_tier, reasons) do
    %{
      decision_id: "dec_#{System.unique_integer([:positive, :monotonic])}",
      signal_id: signal.signal_id,
      routing_decision: routing_decision,
      risk_tier: risk_tier,
      target_loop: target_loop(signal, routing_decision),
      reasons: reasons,
      created_at: DateTime.utc_now()
    }
  end

  defp target_loop(signal, "allow_candidate") do
    case signal.source do
      "noc" -> "engineering"
      "knowledge" -> "engineering"
      _ -> "human"
    end
  end

  defp target_loop(_signal, _decision), do: "human"

  defp signal_text(signal) do
    [signal.type, signal.source, inspect(signal.subject), inspect(signal.payload)]
    |> Enum.join(" ")
    |> String.downcase()
  end

  defp contains_any?(text, markers), do: Enum.any?(markers, &String.contains?(text, &1))
end
