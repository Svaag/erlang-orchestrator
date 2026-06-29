# Erlang Orchestrator

> Highly experimental. This is a working-title research scaffold for a BEAM-native
> agent orchestration control plane. APIs, data models, runtime choices, and migration
> paths are expected to change quickly.

Working-title BEAM control plane for governed agent orchestration.

This repository is the Elixir/OTP implementation target for the architecture explored
against AS215932's current Agentic Loops: NOC Agent, Engineering Loop, Knowledge Loop,
`agent-core`, and Agentic Observatory.

The MVP focuses on governed orchestration:

- durable signal, trace, handoff, approval, evidence, and feedback state;
- supervised actor-style agents per case/change/artifact/handoff;
- Oban-backed asynchronous work;
- Phoenix JSON APIs and LiveView operator surfaces;
- compatibility ports for the existing Python loops while they are migrated.

## Development

On a host with Elixir/OTP and Postgres installed:

```sh
mix deps.get
mix test
mix ecto.setup
mix phx.server
```

`mix test` runs the current pure contract/policy suite without starting the app.
Use `mix test.db` once local Postgres is available for DB-backed integration tests.

Current local validation:

- `mix deps.get`
- `mix format --check-formatted`
- `mix compile --warnings-as-errors`
- `mix test`

## Docs

- [Architecture](docs/architecture.md)
- [AS215932 rollout](docs/as215932-rollout.md)
- [Compatibility contracts](docs/compatibility-contracts.md)
