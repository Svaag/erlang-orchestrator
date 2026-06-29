defmodule ErlangOrchestrator.Resources.FeedbackEvent do
  @moduledoc "Operator or system feedback attached to an object."

  use ErlangOrchestrator.Resources.BaseResource, table: "feedback_events"

  attributes do
    attribute :feedback_id, :string, allow_nil?: false, public?: true
    attribute :target_type, :string, allow_nil?: false, public?: true
    attribute :target_id, :string, allow_nil?: false, public?: true
    attribute :actor_id, :string, default: "", public?: true
    attribute :feedback_type, :string, allow_nil?: false, public?: true
  end

  identities do
    identity :unique_feedback_id, [:feedback_id]
  end
end
