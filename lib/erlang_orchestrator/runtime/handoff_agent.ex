defmodule ErlangOrchestrator.Runtime.HandoffAgent do
  @moduledoc "Supervised actor for one cross-loop handoff."
  use ErlangOrchestrator.Runtime.BaseAgent, name_prefix: "handoff"
end
