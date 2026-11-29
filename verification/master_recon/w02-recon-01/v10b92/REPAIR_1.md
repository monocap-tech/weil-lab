# V10B92a repair 1

Run 46243311118 job 141284755892 (activation 0261fc2): V10B12a 4/4, V10B13b 5/5, V10B15b 4/4, V10B16a 2/2 and V10B16c 4/4 passed the build and strict named audit. V10B92a failed with two roots:
1. the bare name `residual` is ambiguous with `_root_.residual` (lines 55, 77, 118; the application mismatch at line 69 follows from it);
2. a superfluous `rfl` after the rewrite already closed the goal (line 227, "No goals to be solved").

Repair: qualify `V10B8e.residual` at each use and drop it from the open list; delete the `rfl`. No statement, hypothesis or dependency changes. V10B92a is not admitted from this run (sorryAx in its printed axioms).
