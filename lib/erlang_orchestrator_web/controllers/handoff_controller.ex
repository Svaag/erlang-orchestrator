defmodule ErlangOrchestratorWeb.HandoffController do
  use Phoenix.Controller, formats: [:json]

  alias ErlangOrchestrator.Ports.NOCSignature
  alias ErlangOrchestrator.Workers.HandoffDeliveryWorker
  alias ErlangOrchestratorWeb.Controllers.Helpers

  def update(conn, %{"id" => handoff_id} = params) do
    signed_body = Map.delete(params, "id")

    with :ok <- NOCSignature.verify_if_configured(conn, signed_body) do
      Helpers.enqueue(conn, HandoffDeliveryWorker, Map.put(params, "handoff_id", handoff_id))
    else
      {:error, reason} ->
        conn
        |> put_status(:unauthorized)
        |> json(%{status: "error", error: to_string(reason)})
    end
  end
end
