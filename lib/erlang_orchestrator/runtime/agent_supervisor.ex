defmodule ErlangOrchestrator.Runtime.AgentSupervisor do
  @moduledoc """
  Dynamic supervisor for per-object agents.

  Each case, change, artifact, and handoff can own an isolated process. Persistent
  state belongs in Postgres; processes cache active orchestration context.
  """

  use DynamicSupervisor

  def start_link(opts), do: DynamicSupervisor.start_link(__MODULE__, opts, name: __MODULE__)

  @impl true
  def init(_opts), do: DynamicSupervisor.init(strategy: :one_for_one)

  def ensure_child(kind, id) when kind in [:case, :change, :artifact, :handoff] do
    spec = {agent_module(kind), id: id}
    DynamicSupervisor.start_child(__MODULE__, spec)
  end

  defp agent_module(:case), do: ErlangOrchestrator.Runtime.NocCaseAgent
  defp agent_module(:change), do: ErlangOrchestrator.Runtime.EngineeringChangeAgent
  defp agent_module(:artifact), do: ErlangOrchestrator.Runtime.KnowledgeArtifactAgent
  defp agent_module(:handoff), do: ErlangOrchestrator.Runtime.HandoffAgent
end
