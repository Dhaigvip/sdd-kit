---
name: sdd
description: Spec-driven development. Use for any change to what the system does (a feature, a behaviour change, a bug fix, a review comment about behaviour) in a project with *.spec.md specs. The spec changes and is reviewed before any code.
---

# Spec-driven development

The specs (`*.spec.md` files) say what the system does. Code and tests follow them. Never change behaviour without a
spec change, and never write code before the user has approved the spec change.

## 1. Specify

1. **A spec belongs to a feature, not to a project.** One feature has one spec, even when its code spans several
   projects, for example an API endpoint, business logic and UI.
   - A feature that spans projects: `specs/<feature>.spec.md` at the solution root.
   - A feature inside one project: `<feature>.spec.md` in that project, or in `specs/` at the root.

   Open the spec of the feature you are changing. If the feature has no spec yet, copy `spec-template.md` from this
   skill's folder to `<feature>.spec.md` in the right place and fill it in.
2. Write what the system does, not how. One requirement per behaviour a user or client can observe, at the entry
   point where they observe it (API, UI or CLI). Code behind those entry points, such as business logic, has no
   requirement of its own. One `### <ID> <title>` per requirement, with a short paragraph: "When ..., the system ...".
3. IDs: a new requirement gets the next free number of the spec's prefix. Never reuse or renumber an ID. A removed
   requirement's ID is not given out again.
4. Version: major for removed or changed behaviour, minor for added behaviour, patch for wording only. Add a change-log
   entry naming the IDs: `- 1.3.0 (2026-12-02): Added TODO-007; changed TODO-002.`
5. Set `Status: Draft`.
6. Show the spec diff and **stop**. Wait for the user's approval. When they approve, set `Status: Approved`.

## 2. Plan

Write in the chat: the approach, the files affected, the risks, and small tasks that can each be reviewed on their
own. For a feature that spans projects, one task per project. Each task names the requirement IDs it covers.
**Stop** and wait for the user's go-ahead.

## 3. Implement

For each task:

1. Write the end-to-end test that proves the requirement, named after its ID. It fails first.
2. Write the code until it passes.

One end-to-end test per requirement, through the entry point the requirement names. Name the ID in the test so the
check finds it:

| Language | How |
|---|---|
| C# (xUnit) | `[Trait("Requirement", "TODO-004")]` |
| Python (pytest) | `@pytest.mark.requirement("TODO-004")` |
| JavaScript, TypeScript | The test name starts with the ID: `test("TODO-004 a to-do can have a due date", ...)` |

A requirement no test can prove gets `Verified: manual` in its section instead.

## 4. Verify

1. Run the tests of every project the change touched.
2. From the solution root, run the spec check in this skill's folder, passing every test folder of the solution:

   ```powershell
   & .claude\skills\sdd\check-specs.ps1 -Tests test\Api.Tests, test\Web.Tests
   ```

   It finds the specs itself. Fix what it reports; tell the user about anything you cannot fix.
3. Summarise for the user: the spec change, the code change, and which tests prove which IDs.

The user does not run these; you do.

## Bugs and review comments

- **The spec states the expected behaviour:** write a failing test that names that requirement's ID, then fix the
  code. The spec does not change.
- **The spec is wrong or silent:** start at step 1 with a spec change.
