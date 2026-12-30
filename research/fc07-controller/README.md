# FC-07 deliberation controller v0.1

Local, bounded Codex CLI controller. Research only; no Lean execution, CI, merge, main writes, gate changes or theorem admission. Read root AGENTS.md and live issue #193. Owner retains mathematical authority. Starts at verified Pass 28; next is Pass 29. Do not run this concurrently with manual passes or another writer.

## Start
In a dedicated clean clone of monocap-tech/weil-lab, with authenticated git/gh and a signed-in current Codex CLI:
```sh
git fetch origin
git switch research/fc07-right-continuation
git pull --ff-only origin research/fc07-right-continuation
python3 research/fc07-controller/controller.py --self-test
python3 research/fc07-controller/controller.py --passes 1
# after inspecting the first result:
python3 research/fc07-controller/controller.py --passes 3 --publish
```
Without --publish, runs one proposal/review only and prints the candidate; no repo writes. With --publish, each independently reviewed paper checkpoint and state update is committed together, pushed non-forced, read back from origin, and linked to issue #193 before another pass starts. A separate human must review mathematical claims; model review is not independent external certification. Default stop on blocked/rejected review, repeated fingerprint, or two consecutive nonadvancing passes. Bound each CLI call by timeout; no automatic retries or scheduling. Local lock prevents concurrent runs in the same checkout; remote non-fast-forward rejection prevents competing branch overwrites. Stop on custody failure. A local unpushed commit or missing issue receipt must be reconciled manually before restarting. Never reset or force push. Credentials stay outside the repository. Codex may use subscription allowance or API credits; set budget externally. The harness itself has no API keys.

Scope: research/fc07-right-continuation, research/fc07-controller/state.json and new handoffs/agent/fc07-codex-passNNN.md only. Root AGENTS.md is unchanged. No workflow installed. CLI model default is user configuration; no model hard-coded. Sources from other repos must be inspected at exact pins; provide accessible sibling clones if needed. If inaccessible, stop; do not guess. Review prompts instruct source comparison, counterexample search and quantifier audit. The deterministic controller checks structure and custody, not mathematical truth.
