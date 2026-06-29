defmodule ErlangOrchestrator.Workers.SignalIngestWorker do
  @moduledoc "Normalize a signal, store it, and route it through the matching actor."

  use Oban.Worker, queue: :signals, max_attempts: 5

  alias ErlangOrchestrator.Contracts.Signal
  alias ErlangOrchestrator.Persistence
  alias ErlangOrchestrator.Runtime.AgentSupervisor

  @impl Oban.Worker
  def perform(%Oban.Job{args: args}) do
    with {:ok, signal} <- Signal.normalize(args),
         :ok <- Persistence.store_signal(signal),
         {:ok, decision} <- route(signal),
         :ok <- Persistence.store_decision(decision) do
      :ok
    else
      {:error, reason} -> {:error, inspect(reason)}
      error -> error
    end
  end

  defp route(signal) do
    {kind, subject_id} = subject_ref(signal)
    AgentSupervisor.ensure_child(kind, subject_id)
    module = agent_module(kind)
    module.ingest(subject_id, signal)
  end

  defp subject_ref(%Signal{subject: %{"case_id" => id}}), do: {:case, id}
  defp subject_ref(%Signal{subject: %{"change_id" => id}}), do: {:change, id}
  defp subject_ref(%Signal{subject: %{"artifact_id" => id}}), do: {:artifact, id}
  defp subject_ref(%Signal{subject: %{"handoff_id" => id}}), do: {:handoff, id}
  defp subject_ref(%Signal{signal_id: id}), do: {:case, id}

  defp agent_module(:case), do: ErlangOrchestrator.Runtime.NocCaseAgent
  defp agent_module(:change), do: ErlangOrchestrator.Runtime.EngineeringChangeAgent
  defp agent_module(:artifact), do: ErlangOrchestrator.Runtime.KnowledgeArtifactAgent
  defp agent_module(:handoff), do: ErlangOrchestrator.Runtime.HandoffAgent
end
