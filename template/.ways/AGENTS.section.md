<!-- ways-of-working:start -->
## Ways of working

- People decide what and why, and own anything costly to undo. Agents decide how.
- Start from a ticket with a checkable "Done when". Write a spec only when a wrong turn would be costly.
- Whoever made a change does not get the last word on it. Use a fresh agent or a person.
- Show evidence, and say what you did not verify.
- Ask a person before changing: sign-in, customer data access, money, secrets, database structure, deployment or this list. Changes reach production only through the release pipeline.

Skills are in `.agents/skills/`: `ticket`, `verify`, `daily`, `retro`. `make flow` shows what is waiting.
<!-- ways-of-working:end -->
