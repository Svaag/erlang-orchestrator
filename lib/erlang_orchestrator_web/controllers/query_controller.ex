defmodule ErlangOrchestratorWeb.QueryController do
  use Phoenix.Controller, formats: [:json]

  alias Ecto.Adapters.SQL
  alias ErlangOrchestrator.Repo

  def loops(conn, _params),
    do:
      json(conn, %{
        loops:
          rows(
            "select loop_id, display_name, kind, status, payload from loops order by inserted_at desc limit 200"
          )
      })

  def runs(conn, _params),
    do:
      json(conn, %{
        runs:
          rows(
            "select run_id, loop_id, trace_id, status, payload from runs order by updated_at desc limit 200"
          )
      })

  def cases(conn, _params), do: json(conn, %{cases: case_rows()})

  def handoffs(conn, _params),
    do:
      json(conn, %{
        handoffs:
          rows(
            "select handoff_id, case_id, source_loop, target_loop, objective, status, payload from handoffs order by updated_at desc limit 200"
          )
      })

  def topology(conn, _params) do
    loops = rows("select loop_id, display_name, kind, status from loops order by loop_id")

    nodes =
      [%{node_id: "erlang-orchestrator", kind: "control_plane", label: "Erlang Orchestrator"}] ++
        Enum.map(loops, fn loop ->
          %{
            node_id: loop["loop_id"],
            kind: loop["kind"],
            label: loop["display_name"] || loop["loop_id"],
            status: loop["status"]
          }
        end)

    edges =
      Enum.map(loops, fn loop ->
        %{source_id: loop["loop_id"], target_id: "erlang-orchestrator", kind: "emits_signal"}
      end)

    json(conn, %{nodes: nodes, edges: edges})
  end

  defp case_rows do
    rows("""
    select distinct case_id, graph_id as source_loop, max(timestamp) as last_event_at
    from trace_events
    where case_id is not null
    group by case_id, graph_id
    order by last_event_at desc
    limit 200
    """)
  end

  defp rows(sql) do
    %{columns: columns, rows: result_rows} = SQL.query!(Repo, sql, [])

    Enum.map(result_rows, fn row ->
      columns
      |> Enum.zip(row)
      |> Map.new()
    end)
  end
end
