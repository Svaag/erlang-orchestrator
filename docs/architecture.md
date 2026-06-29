# Erlang Orchestrator Architecture

Status: highly experimental working-title architecture. Treat this repository as a
research and migration scaffold, not a stable platform contract.

## Purpose

`erlang-orchestrator` is a BEAM-native control plane for governed business agent
orchestration. It is designed for any business that has multiple AI-powered loops
handling support, operations, engineering, knowledge management, sales operations, or
security workflows.

The first proof is AS215932, where the existing Python loops are:

- NOC Agent Loop;
- Engineering Agent Loop;
- Knowledge Loop;
- `agent-core` trace collector;
- Agentic Observatory.

## MVP Boundary

The MVP improves orchestration, not autonomy. It centralizes:

- signal intake;
- durable trace/event storage;
- handoff state;
- policy routing;
- human approvals;
- operator feedback;
- evidence packets;
- verification objectives;
- compatibility ports into legacy loops.

The MVP does not introduce new autonomous production mutation. Mutative work remains
behind existing human gates and legacy-loop safety rails.

## Runtime Model

The service uses OTP as the orchestration substrate:

- Phoenix exposes JSON APIs and LiveView operator surfaces.
- Ash resources define the durable control-plane model.
- Postgres stores state.
- Oban owns durable asynchronous work.
- DynamicSupervisor owns per-object agent processes.
- Jido is the intended agent/signal runtime as the skeleton evolves beyond GenServer
  compatibility actors.

Each business object gets an isolated actor:

- `case:<id>` for operational/support/customer cases;
- `change:<id>` for engineering or product changes;
- `artifact:<id>` for knowledge lifecycle;
- `handoff:<id>` for cross-loop transfer and verification.

Actors are intentionally cache/process owners, not the database of record. Postgres is
authoritative.

## Data Model

The core resources are:

- `Loop` and `AgentInstance`;
- `Signal`;
- `Run` and `TraceEvent`;
- `DecisionRecord` and `PolicyDecision`;
- `Handoff` and `Approval`;
- `FeedbackEvent`;
- `EvidencePacket`;
- `ToolInvocation`;
- `KnowledgeArtifact`.

The first schema keeps rich upstream payloads as bounded JSON envelopes. This preserves
compatibility with Python loops while allowing later normalization once BEAM ownership is
stable.

## Flow

1. A business event arrives at `POST /api/v1/signals`.
2. The API enqueues `SignalIngestWorker`.
3. The worker normalizes the signal, stores it, starts or finds the matching actor, and
   asks policy to route it.
4. The actor records a `DecisionRecord`.
5. Follow-on Oban workers deliver handoffs, call compatibility ports, or request
   verification.
6. `TraceEvent` ingestion continuously links execution activity back to runs, cases,
   handoffs, changes, and artifacts.

## Policy

Policy is deterministic and fail-closed. LLMs may classify or summarize, but they do not
authorize work. Sensitive domains and production network changes route to humans by
default.

## Migration Strategy

Existing Python loops remain worker systems until replaced:

- NOC CaseService remains authoritative until `NocCaseAgent` reaches parity.
- Engineering Loop remains the implementation worker until `EngineeringChangeAgent`
  owns change execution.
- Knowledge MCP remains the source of authority-tiered context until
  `KnowledgeArtifactAgent` owns the lifecycle.
- `agent-core` trace producers can point at `/api/v1/trace` immediately.

The cutover is per-surface, not big-bang.
