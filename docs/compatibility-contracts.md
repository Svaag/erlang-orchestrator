# Compatibility Contracts

## `agent-core` TraceEvent

`POST /api/v1/trace` accepts the current Python `agent_core.contracts.tracing.TraceEvent`
JSON shape. Unknown or rich fields are retained inside `payload`.

Important correlation fields:

- `run_id`
- `trace_id`
- `graph_id`
- `node_id`
- `agent_role`
- `case_id`
- `handoff_id`
- `objective_id`
- `change_id`
- `repository`
- `pr_number`
- `commit_sha`

## Signal

`POST /api/v1/signals` accepts:

```json
{
  "signal_id": "sig_optional",
  "type": "noc.alert.changed",
  "source": "noc",
  "subject": {"case_id": "case_1"},
  "correlation_id": "corr_1",
  "risk_tier": 1,
  "authority_refs": [],
  "payload": {},
  "occurred_at": "2026-06-30T00:00:00Z"
}
```

If `signal_id` or `occurred_at` is omitted, the service generates them.

## NOC Loop Console Signature

The HMAC signing contract matches the current Python loop-console pattern:

```text
METHOD_UPPERCASE
request_path
timestamp
canonical_json_body
```

The resulting SHA-256 HMAC is sent as `x-noc-loop-signature`; identity is sent as
`x-noc-loop-identity`; timestamp is sent as `x-noc-loop-timestamp`. The timestamp
freshness window is 300 seconds.

## Handoff Update

`POST /api/v1/handoffs/:id/updates` stores or updates a handoff envelope. The MVP does
not yet enforce the complete LHP-v1 transition table; that belongs in the next tranche.

## Approval

`POST /api/v1/approvals` stores human decisions:

```json
{
  "approval_id": "appr_optional",
  "target_type": "handoff",
  "target_id": "handoff_1",
  "decision": "approved",
  "actor_id": "operator",
  "comment": "reviewed"
}
```

## Feedback

`POST /api/v1/feedback` stores operator or system feedback:

```json
{
  "feedback_id": "fb_optional",
  "target_type": "case",
  "target_id": "case_1",
  "actor_id": "operator",
  "feedback_type": "operator_note",
  "payload": {"comment": "useful diagnosis"}
}
```
