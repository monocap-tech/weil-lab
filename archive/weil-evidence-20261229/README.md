# Weil evidence archive (Dec 29, 2026)

Custody record for GitHub Actions artifacts that the Weil programme still relies on and that expire between Feb 16 and Mar 28, 2027. Requested by the owner on Dec 29, 2026 ("Permanently archive FINAL-COMP artifact 15347051335 before February 28, 2027. Preserve relevant F41/F42 artifacts before expiration."). Custody only: no mathematical standing changes, nothing here is an admission.

## Status

**Copied, Dec 29, 2026 17:42 UTC.** All 403 artifacts are assets of the draft release `weil-evidence-20261229` (release id 502719523) on this repository, copied by run [52570877063](https://github.com/monocap-tech/weil-lab/actions/runs/52570877063) (success; job summary "selected 403 copied 403 already 0 failed 0"). The job re-hashed each ZIP before upload and refused any mismatch. Afterwards, GitHub's own SHA-256 for each release asset was read from the REST API and compared with the manifest: 403/403 present, sizes equal, digests equal. The release also holds `SHA256SUMS-52570877063.txt` and `copy-results-52570877063.json`.

The first launch, run [52569357412](https://github.com/monocap-tech/weil-lab/actions/runs/52569357412), copied nothing: the download followed the artifact redirect with the Authorization header, which the storage host rejects. Fixed in 4705f62. Its incomplete `copy-results-52569357412.json` asset (state "starter") can be ignored.

What was checked before the copy, on Dec 29, 2026 (UTC), from the GitHub API:
- 403 artifacts listed, none expired: tier A 62 (2.28 GB, deadline-critical, expiring Feb 16 to Mar 3), tier B 341 (1.45 GB, the rest of the F41 and F42 branch run evidence, expiring Mar 4 to Mar 28).
- 52 artifacts carry a SHA-256 pinned in a repository record: 51 in `verification/f41/e1/e1-inputs.json` on `formalization/f41-nf690-moment-soundness`, and FINAL-COMP's in `docs/FINAL_COMP_FC_CONTROL_20261129.md` (commit 99e57af5). All 52 equal the digest GitHub reports; none differ.

The release is a draft: visible only to people with write access, and its assets do not expire. Publishing it is a separate owner decision.

## Where the copies go

Draft release `weil-evidence-20261229` on this repository, one asset per artifact named `<artifact id>-<artifact name>.zip`. A release is used because the largest file (NF703 checkpoint, 1.06 GB) is over git's 100 MB limit and the repository is already about 7.8 GB. A draft is visible only to people with write access; publishing it is a separate owner decision. Release assets do not expire.

## How to run the copy (owner's word needed)

1. Push `archive/weil-evidence-20261229/LAUNCH.txt` on this branch containing `TIERS A` (deadline items) or `TIERS A,B` (everything). That push is the only trigger of `.github/workflows/preserve-weil-evidence-20261229.yml`.
2. The job creates the draft release if missing, then for each selected artifact downloads the ZIP, recomputes SHA-256, and uploads it only if the hash equals the manifest digest. Mismatches, missing or expired artifacts are recorded and fail the job at the end; already-copied assets are skipped, so a rerun resumes.
3. It uploads `SHA256SUMS-<run>.txt` and `copy-results-<run>.json` to the release. Afterwards, update the table below with the release asset URLs and the run id.

Manual alternative: download each ZIP from its run page, check `sha256sum` against the manifest, and attach it to the draft release.

## Tier A: deadline-critical (copy before Feb 16, 2027)

| Artifact | Run | Name | Size | Expires (UTC) | GitHub SHA-256 | Pinned hash | Role | Permanent location |
|---|---|---|---|---|---|---|---|---|
| 14459025571 | 44359078922 | `nf631-reference-widened-entries` | 37.2 MB | 2027-02-16 | `e91a83cae117e986…` | none | NF631 receipt (not needed for F41-e1 restore) | release asset `<id>-<name>.zip` |
| 14582437652 | 44626165661 | `nf702-original-global-input-projection` | 55.8 MB | 2027-02-17 | `258637da71e96468…` | none | NF702 receipt (not needed for F41-e1 restore) | release asset `<id>-<name>.zip` |
| 15084125240 | 45746566013 | `nf698-nf705-unified-source` | 0.1 MB | 2027-02-24 | `5ecdd6e9cccf1635…` | none | NF698/NF705 unified receiver source | release asset `<id>-<name>.zip` |
| 15087489586 | 45756287642 | `nf692-nf696-concrete-source` | 0.1 MB | 2027-02-24 | `a377f525f763dc09…` | none | NF692/NF696 concrete receiver source | release asset `<id>-<name>.zip` |
| 15141543134 | 45854170594 | `nf703-unified-compiled-checkpoint` | 1.06 GB | 2027-02-24 | `b79579f019af6cb4…` | none | NF703 compiled checkpoint (F42 receiver input) | release asset `<id>-<name>.zip` |
| 15144848365 | 45871395034 | `nf701-unified-compiled-checkpoint` | 441.3 MB | 2027-02-24 | `addbf4a3360086b4…` | none | NF701 compiled checkpoint (F42 receiver input) | release asset `<id>-<name>.zip` |
| 15147925501 | 45880626067 | `nf690-combined-receiver-source` | 0.0 MB | 2027-02-24 | `c04f565a6694d90e…` | none | F42 NF690Combined join source | release asset `<id>-<name>.zip` |
| 15153250890 | 45880626067 | `nf690-combined-receiver-evidence` | 0.4 MB | 2027-02-24 | `17f2e9d64486f2b3…` | none | NF690Combined receiver evidence | release asset `<id>-<name>.zip` |
| 15153618443 | 45896916657 | `nf618-native-batch01-source` | 0.2 MB | 2027-02-24 | `84014b7a451c54a6…` | none | NF618 native Batch01 source | release asset `<id>-<name>.zip` |
| 15347051335 | 46350039736 | `final-comp-terminal-adapter-46350039736-1` | 0.1 MB | 2027-02-28 | `41f125ebc2d7223d…` | MATCH | FINAL-COMP Nov 30 run evidence (full combined closure, conditional on hnn) | release asset `<id>-<name>.zip` |
| 15414312243 | 46492137443 | `nf618-takeoff02-production` | 3.9 MB | 2027-02-28 | `498766b60d49024b…` | none | NF618 takeoff02 checkpoint (NF618FourthRoot.Audit, F42 receiver input) | release asset `<id>-<name>.zip` |
| 15627135786 | 46915102029 | `f41-common-compiled-dependency-checkpoint` | 400.9 MB | 2027-03-02 | `0b685334088c76cd…` | MATCH | F41 common compiled dependency checkpoint (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15678048275 | 47016661458 | `f41-aggregate-objects-16-31` | 9.6 MB | 2027-03-03 | `6e4a230939333e4e…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15678329910 | 47016661458 | `f41-aggregate-objects-0-15` | 9.5 MB | 2027-03-03 | `2606112c7835bfa4…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15679199681 | 47016661458 | `f41-aggregate-objects-48-63` | 9.5 MB | 2027-03-03 | `0b44a4e2929375f6…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15679754504 | 47016661458 | `f41-aggregate-objects-32-47` | 9.6 MB | 2027-03-03 | `dbdcd04e17b0e4a6…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15681900099 | 47016661458 | `f41-aggregate-objects-64-79` | 9.5 MB | 2027-03-03 | `52d2d0efa95a3bc6…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15682181246 | 47016661458 | `f41-aggregate-objects-80-95` | 9.5 MB | 2027-03-03 | `0b46ebba49a802ab…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15683786400 | 47016661458 | `f41-aggregate-objects-96-111` | 9.6 MB | 2027-03-03 | `ea2b85ace9500766…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15684480502 | 47016661458 | `f41-aggregate-objects-112-127` | 9.5 MB | 2027-03-03 | `d8f0c80d40140a39…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15684783183 | 47016661458 | `f41-aggregate-objects-128-143` | 9.5 MB | 2027-03-03 | `067c502bf7dba561…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15690137856 | 47016661458 | `f41-aggregate-objects-160-175` | 9.5 MB | 2027-03-03 | `8f20872c1ed8b6bf…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15694973847 | 47016661458 | `f41-aggregate-objects-192-207` | 27.3 MB | 2027-03-03 | `1e468d5272357f48…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15704433152 | 47016661458 | `f41-aggregate-objects-208-223` | 27.2 MB | 2027-03-03 | `21284275d927a18d…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15704614435 | 47016661458 | `f41-aggregate-objects-240-241` | 3.4 MB | 2027-03-03 | `ef3e46cbc7164c06…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15710872391 | 47016661458 | `f41-aggregate-objects-224-239` | 27.3 MB | 2027-03-03 | `807784639ca1504e…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15736605542 | 47130994986 | `f41-r8-recovered-row-145` | 0.6 MB | 2027-03-03 | `cac5ff3c29d3d967…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15738159218 | 47130994986 | `f41-r8-recovered-row-152` | 0.6 MB | 2027-03-03 | `0cd0680d00a32ea4…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15738345046 | 47130994986 | `f41-r8-recovered-row-144` | 0.6 MB | 2027-03-03 | `7cee120799ca63e4…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15738675774 | 47130994986 | `f41-r8-recovered-row-147` | 0.6 MB | 2027-03-03 | `d6d403425af645d0…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15739069906 | 47130994986 | `f41-r8-recovered-row-154` | 0.6 MB | 2027-03-03 | `d0a10eeb0daa569f…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15739087830 | 47130994986 | `f41-r8-recovered-row-151` | 0.6 MB | 2027-03-03 | `2cdbae82b244c14b…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15739326683 | 47130994986 | `f41-r8-recovered-row-149` | 0.6 MB | 2027-03-03 | `10da0e7c618fc299…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15739468865 | 47130994986 | `f41-r8-recovered-row-153` | 0.6 MB | 2027-03-03 | `4a23fe28649bb9c3…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15740005730 | 47130994986 | `f41-r8-recovered-row-146` | 0.6 MB | 2027-03-03 | `25dee4dc881d09c7…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15740007422 | 47130994986 | `f41-r8-recovered-row-148` | 0.6 MB | 2027-03-03 | `f793529e71c75bd6…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15740121683 | 47130994986 | `f41-r8-recovered-row-150` | 0.6 MB | 2027-03-03 | `b965aa671878f31a…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15742983734 | 47130994986 | `f41-r8-recovered-row-158` | 0.6 MB | 2027-03-03 | `1049f230409da310…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15743157376 | 47130994986 | `f41-r8-recovered-row-157` | 0.6 MB | 2027-03-03 | `261f180d660104d5…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15743470312 | 47130994986 | `f41-r8-recovered-row-155` | 0.6 MB | 2027-03-03 | `d525fc6d1815cf54…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15744077464 | 47130994986 | `f41-r8-recovered-row-159` | 0.6 MB | 2027-03-03 | `c538ae0ed9284adc…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15745085984 | 47130994986 | `f41-r8-recovered-row-156` | 0.6 MB | 2027-03-03 | `03ad629ad14f2719…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15745933843 | 47130994986 | `f41-r8-recovered-row-178` | 0.6 MB | 2027-03-03 | `40deb70cc18595ee…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15746015956 | 47130994986 | `f41-r8-recovered-row-176` | 0.6 MB | 2027-03-03 | `8c47f57cfc9a8c87…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15746433326 | 47130994986 | `f41-r8-recovered-row-179` | 0.6 MB | 2027-03-03 | `b1384667ad1f7065…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15749208761 | 47130994986 | `f41-r8-recovered-row-181` | 0.6 MB | 2027-03-03 | `357367ca71c8ed6a…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15749989027 | 47130994986 | `f41-r8-recovered-row-183` | 0.6 MB | 2027-03-03 | `ec8f346cd55052e2…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15750085343 | 47130994986 | `f41-r8-recovered-row-180` | 0.6 MB | 2027-03-03 | `e488245741c51bf4…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15752384505 | 47130994986 | `f41-r8-recovered-row-186` | 0.6 MB | 2027-03-03 | `b2e281bfaf3e278f…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15752710975 | 47130994986 | `f41-r8-recovered-row-184` | 0.6 MB | 2027-03-03 | `79392b8287da0d4e…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15756641626 | 47130994986 | `f41-r8-recovered-row-188` | 0.6 MB | 2027-03-03 | `dcab07b21fd31a99…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15756699732 | 47130994986 | `f41-r8-recovered-row-189` | 0.6 MB | 2027-03-03 | `c01a39cd7f86a79c…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15757849144 | 47130994986 | `f41-r8-recovered-row-191` | 1.6 MB | 2027-03-03 | `22a87c969889a7ef…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15753887402 | 47159940432 | `f41-r9-recovered-row-177` | 0.6 MB | 2027-03-03 | `ebb2c53737f2b314…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15755312083 | 47159940432 | `f41-r9-recovered-row-182` | 0.6 MB | 2027-03-03 | `5a76269f84c199ae…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15766595227 | 47182104985 | `f41-r10-recovered-row-185` | 0.6 MB | 2027-03-03 | `83971b5e37da4bc6…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15768255404 | 47182104985 | `f41-r10-recovered-row-187` | 0.6 MB | 2027-03-03 | `4a3404b599575eee…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15777472146 | 47211461184 | `f41-r11-recovered-row-190` | 0.6 MB | 2027-03-03 | `f27bc4da9ebf6985…` | MATCH | F41 row archive (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15779457239 | 47215083283 | `f41-r11-aggregate-original-242-row-kernel-evidence` | 0.5 MB | 2027-03-03 | `b63d8f6a81470a01…` | MATCH | F41 Dec 3 242-row aggregate (F41-e1 input) | release asset `<id>-<name>.zip` |
| 15781302197 | 47220040761 | `f41-r11b-original-242-row-independent-final-custody` | 0.0 MB | 2027-03-03 | `81a5831306bd8fb7…` | MATCH | F41 r11b final custody (F41-e1 input) | release asset `<id>-<name>.zip` |
| 17996798779 | 52158868322 | `f41-c1-production` | 75.3 MB | 2027-03-27 | `dd1232d83e7e5a52…` | MATCH | F41-c1/c2 (F41-e1 input) | release asset `<id>-<name>.zip` |
| 17998406634 | 52164989621 | `f41-c2-full-bank-acceptance` | 0.0 MB | 2027-03-27 | `0508b995fc4ce641…` | MATCH | F41-c1/c2 (F41-e1 input) | release asset `<id>-<name>.zip` |

## Tier B: other F41 and F42 run evidence

341 artifacts from 63 successful runs on `formalization/f42-p07c-packed-pilot` and `formalization/f41-nf690-moment-soundness`, expiring Mar 4 to Mar 28, 2027. Full list with ids, runs, sizes and digests in `manifest.json`. Permanent location: draft release `weil-evidence-20261229`, one asset each, named `<artifact id>-<artifact name>.zip`.

## Not included

- IV106 Bank 27 run artifacts (owner disposition Dec 29: retired; failure constraints preserved in text on the branch). Some expire about Jan 2-3, 2027.
- CR-INT and CR-ALP artifacts on canonical-return (not attached to this session; CR-INT audit still running).
- Expired artifacts on the F41 and F42 branches: none found.

## Files

- `manifest.json`: every artifact with id, name, run, branch, head sha, size, GitHub digest, expiry, tier, role and pinned-hash check.
- `preserve.py`, `../../.github/workflows/preserve-weil-evidence-20261229.yml`: the prepared copy job (inert until LAUNCH.txt is pushed).
