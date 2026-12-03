---
paths:
  - "**/*.cs"
---

# C# coding standard

- Every public type has a `/// <summary>` on what it is or does.
- Request and response bodies are records, named after what they hold: `AddTodo`, `Todo`.
- An endpoint returns `Results.*` for every outcome, never throws for an expected one such as a missing to-do.
