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

## v0.2 — provider-neutral execution adapter and telemetry (2026-12-30)
The Codex path above is unchanged (`--backend codex` is the default). Two backends share the same deterministic custody path (`preflight` → deliberation → separate review → `publish` with commit, non-forced push, remote readback, #193 receipt):

- `--backend claude-cli`: one fresh read-only `claude -p` process per deliberation and per review (Read/Grep/Glob and read-only git only; no edits or web). Needs a signed-in Claude Code CLI.
- `--backend staged`: for a supervising agent (for example a Claude Code session whose CLI cannot be started headless). The controller pauses between stages and the supervisor supplies each model response as a file produced by a separate fresh read-only subagent with no shared conversation context:
```sh
C=research/fc07-controller/controller.py
python3 $C --backend staged --stage prepare [--publish]   # custody checks; writes prompt under .git/fc07-controller/runs/<id>/
python3 $C --backend staged --stage candidate --input candidate.json   # schema, fingerprint, duplicate check; writes review prompt
python3 $C --backend staged --stage review --input review.json         # ACCEPT/REJECT; without --publish the cycle ends here, no repo writes
python3 $C --backend staged --stage publish                            # commit, push, readback, #193 receipt, cursor advance
python3 $C --backend staged --stage heartbeat | --stage abort --reason "..."
```
The lock is held across stages; any hold releases it and records the blocker. Stage order, the parent head and the state hash are re-checked before publish, so a concurrent writer causes a hold, never an overwrite.

Packets from non-Codex backends are `handoffs/agent/fc07-claude-passNNN.md`. GitHub access uses REST (`gh api`) only, with explicit paging, so it runs where `gh issue` porcelain is unavailable.

**Telemetry.** One #193 comment marked `<!-- fc07-controller-telemetry v1 -->`, edited in place at every stage (edits do not notify): stage, active pass, mode, backend, heartbeat, last review verdict, blockers, last verified checkpoint, cursor, nonadvancing count. It is excluded from the receipt check and from model context. Local copy: `.git/fc07-controller/telemetry.json`. The last verified checkpoint changes only after readback and receipt succeed.

**Tests.** `python3 research/fc07-controller/controller.py --self-test` (schema/parser) and `python3 research/fc07-controller/smoke_test.py` (throwaway repo with a local bare remote and stubbed GitHub: unpublished cycle, publish/readback/receipt, telemetry exclusion, duplicate, REJECT, concurrent writer, nonadvancing hold). Neither touches the real remote.
