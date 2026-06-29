defmodule ErlangOrchestrator.Resources do
  @moduledoc "Ash domain for the orchestration control plane."

  use Ash.Domain

  resources do
    resource ErlangOrchestrator.Resources.Loop
    resource ErlangOrchestrator.Resources.AgentInstance
    resource ErlangOrchestrator.Resources.Signal
    resource ErlangOrchestrator.Resources.Run
    resource ErlangOrchestrator.Resources.TraceEvent
    resource ErlangOrchestrator.Resources.DecisionRecord
    resource ErlangOrchestrator.Resources.Handoff
    resource ErlangOrchestrator.Resources.Approval
    resource ErlangOrchestrator.Resources.FeedbackEvent
    resource ErlangOrchestrator.Resources.EvidencePacket
    resource ErlangOrchestrator.Resources.ToolInvocation
    resource ErlangOrchestrator.Resources.KnowledgeArtifact
    resource ErlangOrchestrator.Resources.PolicyDecision
  end
end
