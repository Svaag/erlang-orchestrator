defmodule ErlangOrchestrator.Persistence do
  @moduledoc """
  Thin persistence helpers used by the MVP ingestion workers.

  Ash resources define the public domain model. These helpers use `insert_all`
  for simple idempotent ingestion paths where the source event already carries a
  stable external identifier.
  """

  alias ErlangOrchestrator.Contracts.{Signal, TraceEvent}
  alias ErlangOrchestrator.Repo

  def store_signal(%Signal{} = signal) do
    now = DateTime.utc_now()

    Repo.insert_all(
      "signals",
      [
        %{
          id: Ecto.UUID.generate(),
          signal_id: signal.signal_id,
          type: signal.type,
          source: signal.source,
          subject: signal.subject,
          correlation_id: signal.correlation_id,
          risk_tier: signal.risk_tier,
          authority_refs: signal.authority_refs,
          payload: signal.payload,
          occurred_at: signal.occurred_at,
          inserted_at: now,
          updated_at: now
        }
      ],
      on_conflict: :nothing,
      conflict_target: [:signal_id]
    )

    :ok
  end

  def store_decision(decision) when is_map(decision) do
    now = DateTime.utc_now()

    Repo.insert_all(
      "decision_records",
      [
        %{
          id: Ecto.UUID.generate(),
          decision_id: decision.decision_id,
          signal_id: decision.signal_id,
          routing_decision: decision.routing_decision,
          target_loop: decision.target_loop,
          risk_tier: decision.risk_tier,
          reasons: decision.reasons,
          payload:
            Map.drop(decision, [
              :decision_id,
              :signal_id,
              :routing_decision,
              :target_loop,
              :risk_tier,
              :reasons
            ]),
          inserted_at: now,
          updated_at: now
        }
      ],
      on_conflict: :nothing,
      conflict_target: [:decision_id]
    )

    :ok
  end

  def store_trace_event(%TraceEvent{} = event) do
    now = DateTime.utc_now()

    Repo.insert_all(
      "trace_events",
      [
        %{
          id: Ecto.UUID.generate(),
          event_id: event.event_id,
          event_type: event.event_type,
          summary: event.summary,
          run_id: event.run_id,
          trace_id: event.trace_id,
          graph_id: event.graph_id,
          node_id: event.node_id,
          agent_role: event.agent_role,
          case_id: event.case_id,
          handoff_id: event.handoff_id,
          change_id: event.change_id,
          repository: event.repository,
          cost: event.cost,
          payload: trace_payload(event),
          timestamp: event.timestamp,
          inserted_at: now,
          updated_at: now
        }
      ],
      on_conflict: :nothing,
      conflict_target: [:event_id]
    )

    upsert_run(event, now)
    :ok
  end

  def store_handoff_update(handoff_id, attrs) do
    now = DateTime.utc_now()

    Repo.insert_all(
      "handoffs",
      [
        %{
          id: Ecto.UUID.generate(),
          handoff_id: handoff_id,
          case_id: attrs["case_id"] || attrs[:case_id],
          source_loop: attrs["source_loop"] || attrs[:source_loop],
          target_loop: attrs["target_loop"] || attrs[:target_loop],
          objective: attrs["objective"] || attrs[:objective] || "",
          status: attrs["status"] || attrs[:status] || "requested",
          correlation_id: attrs["correlation_id"] || attrs[:correlation_id],
          payload: attrs,
          inserted_at: now,
          updated_at: now
        }
      ],
      on_conflict: {:replace, [:status, :payload, :updated_at]},
      conflict_target: [:handoff_id]
    )

    :ok
  end

  def store_approval(attrs) do
    now = DateTime.utc_now()

    approval_id =
      attrs["approval_id"] || attrs[:approval_id] || "appr_#{System.unique_integer([:positive])}"

    Repo.insert_all(
      "approvals",
      [
        %{
          id: Ecto.UUID.generate(),
          approval_id: approval_id,
          target_type: attrs["target_type"] || attrs[:target_type] || "unknown",
          target_id: attrs["target_id"] || attrs[:target_id] || "unknown",
          decision: attrs["decision"] || attrs[:decision] || "recorded",
          actor_id: attrs["actor_id"] || attrs[:actor_id] || "unknown",
          comment: attrs["comment"] || attrs[:comment] || "",
          payload: attrs,
          inserted_at: now,
          updated_at: now
        }
      ],
      on_conflict: :nothing,
      conflict_target: [:approval_id]
    )

    :ok
  end

  def store_feedback(attrs) do
    now = DateTime.utc_now()

    feedback_id =
      attrs["feedback_id"] || attrs[:feedback_id] || "fb_#{System.unique_integer([:positive])}"

    Repo.insert_all(
      "feedback_events",
      [
        %{
          id: Ecto.UUID.generate(),
          feedback_id: feedback_id,
          target_type: attrs["target_type"] || attrs[:target_type] || "unknown",
          target_id: attrs["target_id"] || attrs[:target_id] || "unknown",
          actor_id: attrs["actor_id"] || attrs[:actor_id] || "",
          feedback_type: attrs["feedback_type"] || attrs[:feedback_type] || "operator_note",
          payload: attrs,
          inserted_at: now,
          updated_at: now
        }
      ],
      on_conflict: :nothing,
      conflict_target: [:feedback_id]
    )

    :ok
  end

  defp upsert_run(%TraceEvent{run_id: nil}, _now), do: :ok

  defp upsert_run(%TraceEvent{} = event, now) do
    Repo.insert_all(
      "runs",
      [
        %{
          id: Ecto.UUID.generate(),
          run_id: event.run_id,
          loop_id: event.graph_id,
          trace_id: event.trace_id,
          status: "unknown",
          started_at: event.timestamp,
          ended_at: event.timestamp,
          payload: %{},
          inserted_at: now,
          updated_at: now
        }
      ],
      on_conflict: {:replace, [:loop_id, :trace_id, :ended_at, :updated_at]},
      conflict_target: [:run_id]
    )
  end

  defp trace_payload(%TraceEvent{} = event) do
    event
    |> Map.from_struct()
    |> Map.drop([:payload])
    |> Map.put(:payload, event.payload)
  end
end
