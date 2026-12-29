# Weil investigation: where you left off and what waits on what

Read-only check on Dec 25, 2026. Times are Pacific. Sources: all three repos’ branches and commits, issues #193, #861, #898, #935, PR #1139, Actions runs since Dec 15, the older Claude project’s notes and Dec 23 chat, and the agent packets.

## Where you left off

Your last real work was on Dec 22 at 6:29 PM, on the off-queue branch formalization/cr-alp-native-checks-closure in canonical-return. You were replacing the trusted computer-assisted boundary of the adopted ALP fixed-collar result with Lean-kernel checks. The last kernel run passed (typed pivot moment identity), and the next gate is the Short.Frame import: Short.lean’s import chain needs a buildable, pinned weil-lab checkout. Before that, from Dec 15 to 20, you pushed F42 from the failed P26a pilot through P28 and P29: the payment terminal, cache and universal entry are admitted, and Wave01 brought the bank to 5,164 of 9,284 modules. ALP finished and was adopted on Dec 20. Nothing else moved after Dec 22 except the agents’ records today.

The short answer to your question: no, F42 Batch01 is not the whole dependency. Batch01 is 83 of the 4,120 modules F42 still has to compile, and F41’s full-bank theorem needs all 4,120.

## Item by item

| Item | Last real step | Next step | Waits on |
| --- | --- | --- | --- |
| 1. F42 | Dec 20: Wave01 accepted (5,164 of 9,284); Batch01 planned. Payment terminal Dec 17, universal entry Dec 18. P26a is superseded. | Batch01 native preflight, production and independent acceptance (83 modules) | Your CI go-ahead for the agents. Then Batch02 (229), Batch04 (223), NF696 receiver closure (1,108), NF698 receiver closure (2,476), combined join (1) |
| 2. F41 / NF690 | Dec 3: 242/242 scoped admission. Today: every one of the 4,508 open tables has a checked receipt. Full-bank theorem generated Nov 29, never compiled | Compile the full-bank theorem | All 4,120 F42 modules, since it imports the combined receiver |
| 3. ALP DR006-A2.2 | Done. Coverage 981/981 and 982/982 on Dec 20, adopted on #935 the same evening for a = 11/10 only | None | Nothing. The Auditor flagged the admission matrix’s “admitted” wording |
| 4. ALP bulk | Done. 60 waves, Dec 16 to 20 | None | Nothing |
| 5. IV106 | Dec 18: repair 04 staged, fixing the binder syntax that failed on Dec 17 | Preflight audit of repair 04 (no CI), then one activation run | An authorized activation run. After Q01: production FFT, terminal bounds, pole and Bank27 steps |
| 6. CR-INT | R5.4 cleared Dec 15, so the named item is done. Lane reached R5.6n; its Dec 20 run failed on a path bug, not a math result | Fix the path, re-run R5.6n | CI go-ahead, and a fix for evidence-branch pushes that GitHub rejected over workflow permission. Then normalization, BB metric lineage and the 240-to-202 reduction |
| 7. IV low/high Schur | Parked on draft PR #1139 since Nov 30 | Resume once its inputs land | The PR says it is source input for F41/F42 receiving work, so it waits on that chain. Likely IV106 too (my inference) |
| 8. FC-07 | Dec 20: your #193 note set the target (critical signed-radical exclusion) and a first subtask | Paper inventory: does the existing geometry give a channel contraction, or what lemma is missing | Nothing technical, and no CI. It is unblocked |
| 9. MA10 | Dec 20: ALP manuscript insert in canonical-return | Decide where the manuscript lives | Your call. weil-lab already has manuscript/assembly-v0.1 from Nov 30 |
| Off-queue: CR-ALP native checks | Dec 22: kernel pass for the typed pivot moment identity | Build Short.lean’s full import chain against a pinned weil-lab commit, re-run the kernel | The pinned checkout. Then the 049 row semantics, then the Checks and PSD steps |

## The dependency chain

- **F42 compile chain:** Batch01, Batch02, Batch04, then the NF696 and NF698 receiver closures, then the combined join. Each wave so far has needed a preflight, a production run and an independent acceptance.
- **F41 waits on all of it.** Once the join compiles, the full-bank theorem can compile. F41’s physical solve also needs entry, cache and payment checks, and F42 has already admitted pieces that look like those three (my reading of the theorem’s premises, not a record).
- **Then a hold you set.** Your Nov 29 release keeps downstream integration and global promotion held, so after the receiver passes, nothing composes further until you lift it.
- **Then IV.** The F41/F42 receiving work is what PR #1139 (IV low/high Schur) is parked for.
- **Independent lanes:** IV106, CR-INT, CR-ALP native checks, FC-07 and MA10 don’t wait on F42. The ALP adoption already paid the fixed-collar edge FC-07 needed.
- **A possible shortcut:** F42’s own ledger says to try recovering compiled NF696 and NF698 objects (3,584 modules) before recompiling them. The Dec 17 postflight found no compiled archive on those runs but says the search wasn’t exhaustive.

## Where the records disagree

- The Dec 14 queue names F42 P26a and CR-INT R5.4. Both are out of date: P26a was replaced by P28 and P29, and R5.4 cleared Dec 15. The newer records govern.
- FC-07: your #193 note calls it the active target, but the native checks file written 11 minutes later says FC-07 stays parked in parallel.
- The provenance ledger still says CR-INT’s source is missing (rank 6).
- Yesterday’s summary said FC-07 had no work started. That’s true, but its target and first subtask are set and it is free to work.

## Decisions only you can make

1. Whether the agents may run CI for F42’s waves, starting with Batch01, and whether to try recovering the NF696 and NF698 objects first.
2. Which lane to work while F42 compiles: the native checks branch where you left off, the FC-07 inventory, the IV106 activation run, or the CR-INT re-run.
3. Whether FC-07 is active or parked.
4. Where MA10 lives.
5. Later: whether to lift the downstream integration hold once the F42 receiver passes.

## What I couldn’t check

- Artifact contents. The storage host is blocked here, so I read run logs and metadata, not artifact bytes.
- Whether the CR-INT push rejection needs a new token or only a workflow change.
- Whether the native checks import chain needs any of F42’s uncompiled modules.
- Older project chats before Dec 23.
