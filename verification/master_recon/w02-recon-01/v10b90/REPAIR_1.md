# V10B90 repair 1

Run 46229136579 (job 141240778364, activation 1e40a86) failed with two errors: positivity could not see through the pointwise-sum form of the dominating function (line 126), and the integral subtraction rewrite did not match because the integrability fact carried the generic real-to-complex cast (line 141). Repair: state the pointwise goal explicitly with `change`, and restate the integrability fact with the complex cast. No statement or definition changed.
