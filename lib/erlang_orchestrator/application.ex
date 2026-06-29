defmodule ErlangOrchestrator.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ErlangOrchestratorWeb.Telemetry,
      ErlangOrchestrator.Repo,
      {Phoenix.PubSub, name: ErlangOrchestrator.PubSub},
      {Finch, name: ErlangOrchestrator.Finch},
      ErlangOrchestrator.Runtime.Registry,
      ErlangOrchestrator.Runtime.AgentSupervisor,
      {Oban, Application.fetch_env!(:erlang_orchestrator, Oban)},
      ErlangOrchestratorWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: ErlangOrchestrator.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    ErlangOrchestratorWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
