# Agent Instructions

This repository is the BEAM control plane for governed agent orchestration.

Safety boundary:

- Do not add autonomous production mutation without an explicit human approval path.
- Policy and routing decisions must remain deterministic and auditable.
- LLM output may summarize or classify, but must not authorize work.
- Existing Python loops are compatibility workers until a BEAM module reaches parity.
- Preserve `agent-core` TraceEvent and NOC loop-console compatibility unless a migration
  document updates the contract.

First validation on an Elixir host:

```sh
mix deps.get
mix format --check-formatted
mix compile --warnings-as-errors
mix test
```
