defmodule ErlangOrchestratorWeb.TraceController do
  use Phoenix.Controller, formats: [:json]

  alias ErlangOrchestrator.Workers.TraceIngestWorker
  alias ErlangOrchestratorWeb.Controllers.Helpers

  def create(conn, params), do: Helpers.enqueue(conn, TraceIngestWorker, params)

  def batch(conn, %{"_json" => events}) when is_list(events) do
    jobs =
      Enum.map(events, fn event ->
        event |> TraceIngestWorker.new() |> Oban.insert()
      end)

    accepted = Enum.count(jobs, &match?({:ok, _}, &1))
    json(conn, %{status: "queued", accepted: accepted, rejected: length(jobs) - accepted})
  end

  def batch(conn, %{"events" => events}) when is_list(events),
    do: batch(conn, %{"_json" => events})

  def batch(conn, _params) do
    conn
    |> put_status(:unprocessable_entity)
    |> json(%{status: "error", error: "expected a JSON list or {events: [...]}"})
  end
end
