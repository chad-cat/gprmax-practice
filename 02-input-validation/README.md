# Testing gprMax with invalid inputs

**Question:** Does gprMax give clear error messages when an input file has invalid values?

**How:** I changed one command at a time in a small model and recorded what happened.
`round2.sh` runs 15 such cases (negative conductivity, zero frequency, undefined
material, soil fractions over 1, ...). Results are in `summary.txt`.

**Result:**
- On current master, almost every invalid input is caught with a clear message.
- One case wasn't: a point outside the domain (for example a `#box` larger than the
  domain) ended with a bare `ValueError: x`. Reproducers: `outside_box.in`, `outside_rx.in`.
- I reported it as gprMax issue [#1095](https://github.com/gprMax/gprMax/issues/1095)
  and opened a fix with a regression test in PR [#1104](https://github.com/gprMax/gprMax/pull/1104).

**What I learned:** Always test on the latest master: one error I found on the 4.0.2
release was already fixed there. An unusual input isn't always an invalid model. And a
good bug report needs a minimal reproducer, the cause, and a check that nobody has
reported or fixed it already.
EOF
