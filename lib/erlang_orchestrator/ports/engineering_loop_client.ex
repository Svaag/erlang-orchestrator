defmodule ErlangOrchestrator.Ports.EngineeringLoopClient do
  @moduledoc """
  Compatibility boundary for the current Python Engineering Loop.

  The MVP records intent and leaves actual invocation disabled unless a worker is
  explicitly configured to call a reviewed command wrapper.
  """

  def configured? do
    workspace = Application.get_env(:erlang_orchestrator, :ports, [])[:engineering_workspace]
    is_binary(workspace) and workspace != ""
  end
end
