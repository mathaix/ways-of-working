---
name: verify
description: Prove a change is done. Use before asking for review and when finishing a ticket.
---

# Verify

The goal is evidence someone else can check. Decide how to get it. Cover:

- **Function:** each "Done when" line, on the real thing, including one thing that should fail
- **Quality:** whichever of security, privacy, speed, cost, recovery and accessibility this change can affect
- **Documents:** nothing the change touched is now false

Run the repo's own checks. Then write on the pull request what you checked and what it showed, one line each. List what you did not verify, and why.
