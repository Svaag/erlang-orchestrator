defmodule ErlangOrchestratorWeb.Controllers.Helpers do
  @moduledoc false

  import Phoenix.Controller
  import Plug.Conn, only: [put_status: 2]

  def enqueue(conn, worker, params) do
    case params |> worker.new() |> Oban.insert() do
      {:ok, job} ->
        json(conn, %{status: "queued", job_id: job.id})

      {:error, changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{status: "error", error: inspect(changeset.errors)})
    end
  end
end
