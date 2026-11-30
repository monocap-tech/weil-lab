# FINAL-COMP PFA — isolated remote terminal adapter
2026-11-29. Parent EC closure report 3395b795718dc629ef8163db51fd7f910bfb7add.

Disposition: PASS_PFA_STATIC_STAGING / HOLD_NATIVE_EXECUTION. The exact proposed Takeoff is the single conditional terminal-adapter workflow, not IV/NF computation or an RH claim.

## Frozen input surface
- Manifest d50795a60425e8a00af6d01eebeaa3592bd66efb
- Adapter 23f96e2c5d22cf65944ff31d912c7dcf3d1860d4 (unchanged)
- Assembler f2c1aa77202c7f678f76c3375599d3d62c738e28
- Dormant workflow research/final-comp/final-comp-terminal-adapter.yml.staged, commit 6786779ec7648042f917cd183282222b22685ddd, blob 6b51540bd3065901b7fd3d36960b8330101f4a8f
- Active workflow .github/workflows/final-comp-terminal-adapter.yml does not exist on this branch (404 readback).

The nine external package revisions were read directly from both successful RETURN job 141268316211 and F08 job 139633889893. They agree 9/9. The staged workflow requires the exact package manifest and actual Git HEAD of each package, and Lean 4.34.0 commit 293d5d0c0c3f3dded4688b3ccd6a33939ac5102b.

## Execution plan
1. Read-only isolated control and receiver checkout; receiver at frozen original RETURN IV base; verify input blobs, fetch eight distinct supplier refs, remove checkout auth header, require clean receiver.
2. Python syntax check and inherited source assembly; verify every actual combined project source blob and preserve union closure and inherited receipts. This is a hard gate before native build.
3. Resolve package environment; stop if any package/Lean revision differs. Cache fetch only after package pins pass.
4. Build only WeilDefect.FinalComp.TerminalDiagonalAdapter (including imports), require nonempty fresh olean, record hash, independently query the three exact declarations in a fresh Lean import. Strict allowlist: Classical.choice, Quot.sound, propext only. No extra names or residual audit text.
5. Recheck assembled project source hashes; produce scoped conditional native receipt; preserve failure logs and SHA256 inventory in one artifact. Acceptance requires run/attempt/job/artifact and source readback, not green status alone.

## Release boundary
Next: FC-TO-REMOTE-TERMINAL-ADAPTER. Upon Takeoff authorization, re-read frozen input blobs, copy exactly the staged workflow bytes into its active workflow path on research/final-comp, without skip-ci, and check actual run identity. Do not modify any upstream branch. If write or runner execution cannot be confirmed, record custody/execution hold. No activation in PFA.

Static readback checked all eight selected guard markers, and the workflow was tightened to separate fresh-file assertions, use observed reachability rather than an invented denominator, and pin Lean compiler commit. YAML, embedded shell/Python, actual union closure and native theorem remain unexecuted; no claim of runner readiness beyond source-level staging. The workflow follows inherited v4 action tags and Elan bootstrap URL rather than immutable action/installer pins; actual compiler/package revisions are checked after installation. The 120-minute runner cap is a selected operational bound, not an estimate or mathematical criterion. Local execution is not required. No upstream modifications, workflow dispatch, mathematical promotions or proof of the cofinal sign premise.
