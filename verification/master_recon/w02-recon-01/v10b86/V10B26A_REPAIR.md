# V10B26a — repair of the REGROUP001 diagnostics

Predecessor: native REGROUP001 transcript (V10B26a lines 23, 92, 99). Two causes, repaired in proof text only; no statement, definition, hypothesis or print list changed.

1. Unknown identifier expSeries_div_hasSum_exp: qualify as NormedSpace.expSeries_div_hasSum_exp in exp_series.
2. num_tail used abs_sub_le (three points) with two arguments; use abs_sub. The final arithmetic after it had never been reached; replace it by an explicit factorisation (31! = 31 * 30!, then a factor 2^-30 + 1/31 <= 1).

Not compiled locally. A recurrence of either diagnostic suspends retries.
