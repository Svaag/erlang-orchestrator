defmodule ErlangOrchestrator.Runtime.NocCaseAgent do
  @moduledoc "Supervised actor for one NOC/business case."
  use ErlangOrchestrator.Runtime.BaseAgent, name_prefix: "case"
end
