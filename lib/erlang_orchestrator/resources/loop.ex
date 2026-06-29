defmodule ErlangOrchestrator.Resources.Loop do
  @moduledoc "Registered agentic loop or business automation lane."

  use ErlangOrchestrator.Resources.BaseResource, table: "loops"

  attributes do
    attribute :loop_id, :string, allow_nil?: false, public?: true
    attribute :display_name, :string, public?: true
    attribute :kind, :string, default: "other", public?: true
    attribute :status, :string, default: "unknown", public?: true
    attribute :owner, :string, public?: true
  end

  identities do
    identity :unique_loop_id, [:loop_id]
  end
end
