defmodule ErlangOrchestrator.Repo.Migrations.CreateOrchestratorCore do
  use Ecto.Migration

  def up do
    Oban.Migration.up(version: 12)

    create table(:loops, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:loop_id, :text, null: false)
      add(:display_name, :text)
      add(:kind, :text, null: false, default: "other")
      add(:status, :text, null: false, default: "unknown")
      add(:owner, :text)
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:loops, [:loop_id])

    create table(:agent_instances, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:agent_id, :text, null: false)
      add(:agent_kind, :text, null: false)
      add(:subject_id, :text, null: false)
      add(:status, :text, null: false, default: "idle")
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:agent_instances, [:agent_id])

    create table(:signals, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:signal_id, :text, null: false)
      add(:type, :text, null: false)
      add(:source, :text, null: false)
      add(:subject, :map, null: false, default: %{})
      add(:correlation_id, :text)
      add(:risk_tier, :integer, null: false, default: 0)
      add(:authority_refs, {:array, :map}, null: false, default: [])
      add(:payload, :map, null: false, default: %{})
      add(:occurred_at, :utc_datetime_usec, null: false)
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:signals, [:signal_id])
    create index(:signals, [:source, :type])
    create index(:signals, [:correlation_id])

    create table(:runs, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:run_id, :text, null: false)
      add(:loop_id, :text)
      add(:trace_id, :text)
      add(:status, :text, null: false, default: "unknown")
      add(:started_at, :utc_datetime_usec)
      add(:ended_at, :utc_datetime_usec)
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:runs, [:run_id])
    create index(:runs, [:loop_id])

    create table(:trace_events, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:event_id, :text, null: false)
      add(:event_type, :text, null: false)
      add(:summary, :text, null: false, default: "")
      add(:run_id, :text)
      add(:trace_id, :text)
      add(:graph_id, :text)
      add(:node_id, :text)
      add(:agent_role, :text)
      add(:case_id, :text)
      add(:handoff_id, :text)
      add(:change_id, :text)
      add(:repository, :text)
      add(:cost, :map, null: false, default: %{})
      add(:payload, :map, null: false, default: %{})
      add(:timestamp, :utc_datetime_usec, null: false)
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:trace_events, [:event_id])
    create index(:trace_events, [:run_id])
    create index(:trace_events, [:graph_id])
    create index(:trace_events, [:case_id])
    create index(:trace_events, [:handoff_id])

    create table(:decision_records, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:decision_id, :text, null: false)
      add(:signal_id, :text)
      add(:routing_decision, :text, null: false)
      add(:target_loop, :text)
      add(:risk_tier, :integer, null: false, default: 0)
      add(:reasons, {:array, :text}, null: false, default: [])
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:decision_records, [:decision_id])
    create index(:decision_records, [:signal_id])

    create table(:handoffs, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:handoff_id, :text, null: false)
      add(:case_id, :text)
      add(:source_loop, :text)
      add(:target_loop, :text)
      add(:objective, :text, null: false, default: "")
      add(:status, :text, null: false, default: "requested")
      add(:correlation_id, :text)
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:handoffs, [:handoff_id])
    create index(:handoffs, [:case_id])
    create index(:handoffs, [:status])

    create table(:approvals, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:approval_id, :text, null: false)
      add(:target_type, :text, null: false)
      add(:target_id, :text, null: false)
      add(:decision, :text, null: false)
      add(:actor_id, :text, null: false)
      add(:comment, :text, null: false, default: "")
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:approvals, [:approval_id])
    create index(:approvals, [:target_type, :target_id])

    create table(:feedback_events, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:feedback_id, :text, null: false)
      add(:target_type, :text, null: false)
      add(:target_id, :text, null: false)
      add(:actor_id, :text, null: false, default: "")
      add(:feedback_type, :text, null: false)
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:feedback_events, [:feedback_id])
    create index(:feedback_events, [:target_type, :target_id])

    create table(:evidence_packets, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:evidence_id, :text, null: false)
      add(:target_type, :text)
      add(:target_id, :text)
      add(:authority_level, :text, null: false, default: "A5")
      add(:summary, :text, null: false, default: "")
      add(:refs, {:array, :map}, null: false, default: [])
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:evidence_packets, [:evidence_id])
    create index(:evidence_packets, [:target_type, :target_id])

    create table(:tool_invocations, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:invocation_id, :text, null: false)
      add(:tool, :text, null: false)
      add(:risk_tier, :text, null: false, default: "read_only")
      add(:status, :text, null: false, default: "pending")
      add(:target_id, :text)
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:tool_invocations, [:invocation_id])
    create index(:tool_invocations, [:tool])
    create index(:tool_invocations, [:target_id])

    create table(:knowledge_artifacts, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:artifact_id, :text, null: false)
      add(:case_id, :text)
      add(:handoff_id, :text)
      add(:artifact_type, :text, null: false, default: "memory_card")
      add(:status, :text, null: false, default: "proposed")
      add(:summary, :text, null: false, default: "")
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:knowledge_artifacts, [:artifact_id])
    create index(:knowledge_artifacts, [:case_id])
    create index(:knowledge_artifacts, [:handoff_id])

    create table(:policy_decisions, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:policy_decision_id, :text, null: false)
      add(:policy_ref, :text, null: false)
      add(:target_type, :text)
      add(:target_id, :text)
      add(:result, :text, null: false)
      add(:reasons, {:array, :text}, null: false, default: [])
      add(:payload, :map, null: false, default: %{})
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:policy_decisions, [:policy_decision_id])
    create index(:policy_decisions, [:target_type, :target_id])
  end

  def down do
    drop(table(:policy_decisions))
    drop(table(:knowledge_artifacts))
    drop(table(:tool_invocations))
    drop(table(:evidence_packets))
    drop(table(:feedback_events))
    drop(table(:approvals))
    drop(table(:handoffs))
    drop(table(:decision_records))
    drop(table(:trace_events))
    drop(table(:runs))
    drop(table(:signals))
    drop(table(:agent_instances))
    drop(table(:loops))

    Oban.Migration.down(version: 12)
  end
end
