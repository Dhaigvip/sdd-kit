---
name: commit
description: Commit procedure. Use whenever changes are about to be committed. The developer reviews the diff summary and the message before every commit.
---

# Commit

Never commit without the developer's approval. An approval covers one commit only.

1. **Tests:** check whether tests cover the changed code. If they do, update them to cover the change. If they don't,
   add tests.
2. **Review:** review your own diff for correctness, dead code, comment quality, test coverage, and unintended changes.
3. **Propose:** show the developer the diff summary (files and what changed in each) and the proposed commit message,
   then **stop**. Commit only after the developer's explicit approval.
4. **Message:** describe the change itself. Never mention or link documents or sections. Never add
   `Co-Authored-By: Claude` or any other AI attribution.
5. **Push:** only when the developer asks.
