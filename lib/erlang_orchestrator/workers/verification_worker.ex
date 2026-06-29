defmodule ErlangOrchestrator.Workers.VerificationWorker do
  @moduledoc "Runs verification objectives. MVP records queue acceptance only."

  use Oban.Worker, queue: :verification, max_attempts: 5

  @impl Oban.Worker
  def perform(%Oban.Job{}), do: :ok
end
