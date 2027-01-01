---
name: verify
description: Prove a change is done. Use before asking for review and when finishing a ticket.
---

# Verify

The goal is evidence someone else can check. Decide how to get it. Cover:

- **Functional:** each "Done when" line, on the real thing, including one thing that should fail
- **Non-functional:** whichever of security, privacy, speed, cost, recovery and accessibility this change can affect
- **Documentation:** nothing the change touched is now false

Run the repo's own checks. Then fill this in, one line per check, and put it on the pull request. `make push FILE=` takes it as a file.

```
Functional
- Checked: <done when line> (how, and what it showed)
- Refused, as it should be: <one thing that should fail>
Non-functional
- Checked: <what this change can affect> (how, and what it showed)
Documentation
- Updated: <page>, or nothing affected
Not checked
- <what, and why>
```

Never leave out "Not checked". If everything was checked, write "nothing".
