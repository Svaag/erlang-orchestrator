defmodule ErlangOrchestrator.Workers.LearningWorker do
  @moduledoc "Imports reviewed feedback and learning events. MVP is observe-only."

  use Oban.Worker, queue: :learning, max_attempts: 3

  @impl Oban.Worker
  def perform(%Oban.Job{}), do: :ok
end
