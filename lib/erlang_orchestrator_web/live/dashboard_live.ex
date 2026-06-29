defmodule ErlangOrchestratorWeb.DashboardLive do
  use Phoenix.LiveView

  def mount(_params, _session, socket) do
    {:ok, assign(socket, title: "Erlang Orchestrator")}
  end

  def render(assigns) do
    ~H"""
    <main style="font-family: system-ui; margin: 2rem;">
      <h1>{@title}</h1>
      <p>Governed BEAM control plane for business AI agents.</p>
      <nav>
        <a href="/loops">Loops</a>
      </nav>
    </main>
    """
  end
end
