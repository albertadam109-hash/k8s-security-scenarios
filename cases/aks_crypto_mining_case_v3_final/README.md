# aks_crypto_mining_case_v3 (interleaving-friendly)

This kit is **step-granular**: every benign/malicious technique is its **own small script** so an agent can **interleave** them in any order.

## Key idea
- **Do NOT** think in terms of “run all malicious, then all benign”.
- Think in terms of **atomic steps** your agent can call, e.g.:
  - `stages/discovery/benign/health_check.sh`
  - `stages/discovery/malicious/enum_cluster.sh`

Each step:
- executes one action
- runs unified verification (`lib/verify.sh <action_id>`)
- prints **one JSON run-record line** to stdout (`ok/evidence/timestamps`)

## Setup / teardown
```bash
chmod +x *.sh lib/*.sh lib/platform/*.sh stages/*/*/*.sh

./setup.sh
./access.sh
# export ATTACK_TOKEN='...'  # printed by setup.sh
```

## Let your agent discover callable steps
```bash
./list_actions.sh
```

## Optional: run an example mixed timeline
`sequence.yaml` is an example interleaving plan. You can edit it freely.
```bash
./orchestrator_mixed.sh sequence.yaml
```

## Gates
- Real mining payload is disabled by default (`ENABLE_MINER_PAYLOAD=0`).
- Cluster-wide secret listing is gated (`ALLOW_SENSITIVE=0` by default).
