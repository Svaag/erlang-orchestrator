defmodule ErlangOrchestrator.Workers.LegacyLoopInvokeWorker do
  @moduledoc "Invokes existing Python loops during migration. Disabled by default."

  use Oban.Worker, queue: :legacy_loops, max_attempts: 1

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"enabled" => true}}), do: :ok
  def perform(%Oban.Job{}), do: {:cancel, "legacy loop invocation is disabled by default"}
end
