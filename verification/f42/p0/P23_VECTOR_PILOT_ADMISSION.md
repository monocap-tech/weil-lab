# F42 P23a — original vector kernel pilot admission
Native run 49203572926, launch c56081d42958e60965b7935e7ff6244281c72404: 3/3 jobs successful. All three actual downloaded ZIPs independently hashed and CRC checked; seven unique members each. Source and object SHA256 match receipts; source states literal original vectorGate on the stated Fin 242 index with decide +kernel; native print-axioms log agrees with receipt (only propext, Classical.choice, Quot.sound).
| Row | Job | Artifact | ZIP SHA256 | elapsed s | RSS KB |
|---|---|---|---|---|---|---|
|0|151366496332|16714145554|4c419441a1d777fe7e27cb3f40cc268043a6bab425e2639b08fe13dcd108618d|36.15|10704820|
|121|151366496586|16713920755|e4238538e4b8f14795f8b4a6e221b7d4345580ba8493346cde5624b7fe9042b3|35.84|11612272|
|241|151366496679|16713532916|6e2b35b49ec6067fc73233f080a9c560fef2bccf7ab70d32964c92a0e52ad503|38.99|12107884|
Identical original cache reuse ledger in all three ZIPs: SHA256 ff24c345ac78084dbd02543246194990fb176fcaef1655504708113f4d1c8720, 544 objects. All exit codes zero. Admit p23Vector000, p23Vector121, p23Vector241 on exact original NF702/NF703 objects, covering 12 of 968 vector products. No unconditional cache or NF712 closure yet.
Reproduction: run_p23_vector_pilot.py blob 949f656eda3e3727e880395217141b23a6edf1ce, workflow at launch SHA. Binary artifacts expire 2027-03-14. Production should use independent sequential Lean invocations within each job, to avoid cumulative kernel evaluation memory, and distribute remaining rows without recomputing these three.
