defmodule ErlangOrchestrator.Runtime.EngineeringChangeAgent do
  @moduledoc "Supervised actor for one engineering or business change."
  use ErlangOrchestrator.Runtime.BaseAgent, name_prefix: "change"
end
