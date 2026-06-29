defmodule ErlangOrchestratorWeb.SignalController do
  use Phoenix.Controller, formats: [:json]

  alias ErlangOrchestrator.Workers.SignalIngestWorker
  alias ErlangOrchestratorWeb.Controllers.Helpers

  def create(conn, params), do: Helpers.enqueue(conn, SignalIngestWorker, params)
end
