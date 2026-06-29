defmodule ErlangOrchestrator.Resources.EvidencePacket do
  @moduledoc "Bounded evidence envelope with authority references."

  use ErlangOrchestrator.Resources.BaseResource, table: "evidence_packets"

  attributes do
    attribute :evidence_id, :string, allow_nil?: false, public?: true
    attribute :target_type, :string, public?: true
    attribute :target_id, :string, public?: true
    attribute :authority_level, :string, default: "A5", public?: true
    attribute :summary, :string, default: "", public?: true
    attribute :refs, {:array, :map}, default: [], public?: true
  end

  identities do
    identity :unique_evidence_id, [:evidence_id]
  end
end
