# AS215932 Rollout

## Target Topology

Deploy `erlang-orchestrator` on the existing `loop` VM, bound only to the management
overlay. It should sit next to the current `agent-core-collector` and
`agentic-observatory` until it reaches parity.

Initial environment:

```sh
DATABASE_URL=ecto://erlang_orchestrator:...@127.0.0.1/erlang_orchestrator
NOC_BASE_URL=http://[loop-noc-overlay-ip]:8000
NOC_LOOP_CONSOLE_SECRET=...
KNOWLEDGE_MCP_URL=http://127.0.0.1:8767/mcp
ENGINEERING_WORKSPACE=/var/lib/engineering-loop/workspace
SECRET_KEY_BASE=...
```

## Phase 0: Local Compile

On a host with Elixir installed:

```sh
mix deps.get
mix test
mix ecto.setup
```

Fix any scaffold drift from dependency versions before deploying.

## Phase 1: Trace Mirror

Point current producers at the BEAM endpoint while keeping the existing
`agent-core-collector` online:

- `HYRULE_ENGINEERING_AGENT_CORE_TRACE_COLLECTOR_URL=http://[loop]:4000/api/v1/trace`
- `HYRULE_KNOWLEDGE_AGENT_CORE_TRACE_COLLECTOR_URL=http://[loop]:4000/api/v1/trace`
- `HYRULE_NOC_AGENT_CORE_TRACE_COLLECTOR_URL=http://[loop]:4000/api/v1/trace`

Acceptance:

- trace ingestion is best-effort;
- existing loops continue to succeed if the BEAM endpoint is down;
- `GET /api/v1/runs` shows Engineering, NOC, and Knowledge events.

## Phase 2: Observatory Parity

Replace read paths from `agentic-observatory` with Phoenix routes:

- loops;
- runs;
- cases derived from trace/case references;
- handoffs;
- topology.

Keep actions disabled.

## Phase 3: Handoff Authority

Mirror current LHP-v1 handoffs into the BEAM `handoffs` table and validate transitions in
`HandoffAgent`.

Acceptance:

- Python NOC CaseService and BEAM handoff state agree;
- duplicate callbacks are idempotent;
- invalid transitions fail closed.

## Phase 4: Governor Replacement

Move Reliability Governor routing into `PolicyRouterWorker` and `DecisionRecord`, while
still posting labels/comments for operator visibility.

Acceptance:

- GitHub is no longer the authoritative queue;
- Engineering Loop still only consumes approved work;
- production routing and sensitive domains still require human review.

## Phase 5: Python Loop Porting

Port one loop at a time:

1. Knowledge artifact lifecycle.
2. Engineering change orchestration.
3. NOC case orchestration.

NOC moves last because it has the highest production blast radius.
