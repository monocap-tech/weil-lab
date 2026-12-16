# F42 P28b-R1 postflight / R2 dispatch

R1 native run 49708230195, job 153122052949, failure. Owner and core independently restored and authenticated successfully (including original source, exact dependency receipts, archive and object digests, named axiom logs). R1 failed at bridge line 23:18, unknown identifier `decide_congr`. Failure is a proof-term API error; the proposed repair has not been certified. R1 failure archive 16958971087 SHA256 2faee781083a46612ed6ae5e211b179c89278552a10421e3f3f3ab0a4057f697.

R2 replaces the unavailable lemma with explicit congruence of the decision function on subsingleton Decidable instances. First compile a small generic probe on arbitrary p : Prop and a b : Decidable p. Only upon probe PASS, compile the original bridge with exactly one inserted proof line:
```lean
  all_goals exact congrArg (fun d : Decidable _ => @decide _ d) (Subsingleton.elim _ _)
```
Original frozen bridge source blob 940de64757930f870e1c1114748d98a4bc3e6fe3 unchanged except the derived proof insertion; preserve original, derived source, diff, probe, compilation and strict 2-theorem audit. All definitions, statements and hypotheses retained. Same owner/core independently restored; no concrete numerical rows evaluated. R2 is a candidate test, not a PASS.

Driver 7e4234c31c6b169d261091f62ecef8909399735f; workflow 051d3fd33af9b77fa554599193461b56c19741ee; launch 8a55e6ea2a11fce4ca909da6774817521bfeead7. Native discovery [{"id":49716180296,"status":"in_progress","conclusion":null}].

P25, P27, P28a, and P28b owner/core remain unaffected. P28c held until bridge certification. No newly attached original fast-payment row or NF712 admission. If explicit instance congruence fails on the full goal, inspect the actual proposition differences under explicit pretty printing rather than repeatedly guessing lemma names.
