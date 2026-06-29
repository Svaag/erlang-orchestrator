defmodule ErlangOrchestrator.Workers.TraceIngestWorker do
  @moduledoc "Ingest current agent-core TraceEvent JSON."

  use Oban.Worker, queue: :traces, max_attempts: 5

  alias ErlangOrchestrator.Contracts.TraceEvent
  alias ErlangOrchestrator.Persistence

  @impl Oban.Worker
  def perform(%Oban.Job{args: args}) do
    with {:ok, event} <- TraceEvent.from_agent_core(args),
         :ok <- Persistence.store_trace_event(event) do
      :ok
    else
      {:error, reason} -> {:error, inspect(reason)}
    end
  end
end
