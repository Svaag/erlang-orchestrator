defmodule ErlangOrchestrator.Workers.PolicyRouterWorker do
  @moduledoc "Placeholder queue for heavier policy reconciliation passes."

  use Oban.Worker, queue: :policy, max_attempts: 3

  @impl Oban.Worker
  def perform(%Oban.Job{}), do: :ok
end
