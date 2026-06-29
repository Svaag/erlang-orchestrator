# Development Notes

This repository is highly experimental. Prefer small, reviewable changes and keep
compatibility with the documented AS215932 loop contracts until a migration note says
otherwise.

Baseline validation:

```sh
mix local.hex --force
mix deps.get
mix format --check-formatted
mix compile --warnings-as-errors
mix test
```

`mix test` currently runs with `--no-start` because the initial suite is pure and does
not require Postgres. Use `mix test.db` after local Postgres is running to exercise the
Repo, migrations, Oban, and application boot path.

Expected cleanup items after first compile:

- adjust dependency constraints if Hex has moved since scaffold time;
- run Ash migration generation once resource definitions stabilize;
- replace the temporary GenServer compatibility actors with Jido-native agents;
- add proper LiveView layouts and authentication before production exposure;
- add transition validation for LHP-v1 handoffs.
