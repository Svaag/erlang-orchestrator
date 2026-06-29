defmodule ErlangOrchestrator.Workers.HandoffDeliveryWorker do
  @moduledoc "Records handoff updates and later delivers them to target loops."

  use Oban.Worker, queue: :handoffs, max_attempts: 5

  alias ErlangOrchestrator.Persistence

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"handoff_id" => handoff_id} = args}) do
    Persistence.store_handoff_update(handoff_id, args)
  end

  def perform(%Oban.Job{}), do: {:error, "handoff_id is required"}
end
