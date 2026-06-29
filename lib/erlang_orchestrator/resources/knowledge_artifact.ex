defmodule ErlangOrchestrator.Resources.KnowledgeArtifact do
  @moduledoc "Review-gated learning or knowledge artifact."

  use ErlangOrchestrator.Resources.BaseResource, table: "knowledge_artifacts"

  attributes do
    attribute :artifact_id, :string, allow_nil?: false, public?: true
    attribute :case_id, :string, public?: true
    attribute :handoff_id, :string, public?: true
    attribute :artifact_type, :string, default: "memory_card", public?: true
    attribute :status, :string, default: "proposed", public?: true
    attribute :summary, :string, default: "", public?: true
  end

  identities do
    identity :unique_artifact_id, [:artifact_id]
  end
end
