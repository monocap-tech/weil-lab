# V10B92a repair 3 — new, different error

Run 46244665579 job 141288972808 failed with one parse error introduced by repair 2, line 73: `|*` is read as one token ("unexpected token '|*'"). The line 69 type mismatch did not recur. Repair: put spaces around the `*` after the closing absolute-value bar. No other change.

Basis: the owner's 12:59 approval to push and continue, stopping only if the same error comes back after a repair. This error is not the earlier one.
