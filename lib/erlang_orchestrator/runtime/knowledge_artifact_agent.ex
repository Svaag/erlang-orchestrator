defmodule ErlangOrchestrator.Runtime.KnowledgeArtifactAgent do
  @moduledoc "Supervised actor for one reviewed knowledge artifact lifecycle."
  use ErlangOrchestrator.Runtime.BaseAgent, name_prefix: "artifact"
end
