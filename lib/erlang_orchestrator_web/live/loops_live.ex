defmodule ErlangOrchestratorWeb.LoopsLive do
  use Phoenix.LiveView

  def mount(_params, _session, socket) do
    {:ok, assign(socket, loops: [])}
  end

  def render(assigns) do
    ~H"""
    <main style="font-family: system-ui; margin: 2rem;">
      <h1>Agentic Loops</h1>
      <p>Live loop cards will render from `/api/v1/loops` after the database is initialized.</p>
      <ul>
        <li>NOC Case Agent</li>
        <li>Engineering Change Agent</li>
        <li>Knowledge Artifact Agent</li>
        <li>Handoff Agent</li>
      </ul>
    </main>
    """
  end
end
