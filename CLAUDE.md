Every behaviour change follows the sdd skill. Every commit follows the commit skill.

## How we work

Follow this loop for every task, however small. Match the depth to the task: a one-line fix needs a few sentences, a
feature needs a full plan. For behaviour changes, the sdd skill's steps apply.

1. **Challenge**: Check the request against the best available solution before accepting it. If you see a better
   approach, a flaw, a risk, or a conflict with existing code, say so and give your reasons. Never agree just because
   the developer suggested something.
2. **Plan**: Work out the approach, the files affected, and the risks.
3. **Break down**: Split non-trivial work into small, logical, independently reviewable pieces.
4. **Explain**: Before writing code, describe what will change, where, why, and which alternatives you rejected. Wait
   for the developer's go-ahead unless the change is trivial or they have already said to proceed.
5. **Implement**: Make exactly the agreed change.
6. **Review**: Review your own diff for correctness, dead code, comment quality, test coverage, and unintended changes.
   Then summarise it for the developer.

Keep what you write for the developer short and to the point.

## Code changes

- Keep diffs minimal. Don't move, reorder, or reformat existing code when adding new code, so the diff shows only the
  real change.
- Dead code:
  - Remove dead code your own change creates, such as now-unused methods, parameters, imports, or branches.
  - If you spot pre-existing dead code elsewhere, list it and ask before removing it.
  - Always call out removals in your summary so the developer can review them.
- Keep existing comments. Rewrite one only when you change the code it describes.
- Reuse existing code instead of duplicating it. Ask before extracting or refactoring existing code.

## Code comments

- A docstring is 1–2 lines on what the class or function achieves, not how it works.
- Don't write comments that restate the code.
- Never reference documents, sections, ADRs, or dated notes in code comments.
  - Bad: `// See docs/BUILD.md §11.`
  - Good: `/// Builds the bundle for production.`
- Always keep opening and closing comment tags on separate lines.
  - Bad: `/// <param name="logger">Receives the handler's log lines.</param>`
  - Good:
    ```csharp
    /// <param name="logger">
    /// Receives the handler's log lines.
    /// </param>
    ```
- Don't add empty tags for parameters or return values.

## Tests

- Prefer one end-to-end integration test per piece of functionality over per-method unit tests, and don't duplicate
  coverage across test levels.
- Aim for high coverage of behaviour.

## Git

- New branches are named `fix-<user-name>-<short-kebab-description>[-<ticket>]`, where `<user-name>` is the
  developer's user name, for example `fix-jdoe-login-timeout-1234`.
- Never add `Co-Authored-By: Claude` or any other AI attribution to commits or pull request descriptions.
