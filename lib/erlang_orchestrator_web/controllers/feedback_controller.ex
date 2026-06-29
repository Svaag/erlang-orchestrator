defmodule ErlangOrchestratorWeb.FeedbackController do
  use Phoenix.Controller, formats: [:json]

  alias ErlangOrchestrator.Persistence

  def create(conn, params) do
    :ok = Persistence.store_feedback(params)
    json(conn, %{status: "stored"})
  end
end
