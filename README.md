# sdd-kit

A small kit for spec-driven development: the spec says what the system does, every change starts as a reviewed spec
change, and every requirement is proven by an end-to-end test that names it.

## Contents

| Path | What it is |
|---|---|
| `CLAUDE.md` | The team rules: turns on both skills, and sets how we work, code changes, comments, tests and git |
| `.claude/skills/commit/SKILL.md` | The commit procedure: tests, self-review, the developer's approval, no AI attribution |
| `.claude/skills/sdd/SKILL.md` | The process, as a Claude Code skill |
| `.claude/skills/sdd/spec-template.md` | A new spec |
| `.claude/skills/sdd/check-specs.ps1` | Checks that specs and tests line up; the agent runs it |
| `sample/` | A to-do solution built with the kit, to show it in use |

## The process

| Step | Agent | Developer |
|---|---|---|
| 1. Request | Asks about anything unclear or missing; says so if it sees a flaw, a risk or a better approach. Writes nothing yet | Describes what to build or change, and why |
| 2. Specify | Writes the spec change, sets `Status: Draft`, shows the diff and stops | Reviews; approves or asks for changes |
| | On approval, sets `Status: Approved` | |
| 3. Plan | Writes `<feature>.plan.md` next to the spec (approach, files, risks, a task checklist) and stops | Reviews; gives the go-ahead or asks for changes |
| 4. Implement | For each task, writes the end-to-end test that names the requirement first, then the code, and ticks the task | |
| 5. Verify | Runs the tests and the spec check, fixes what it reports, checks the code adds no behaviour the spec does not state, deletes the plan file, summarises | Reviews the result |

No code is written before the developer approves the spec, and no step after a stop starts without the developer's
approval.

A bug or review comment against behaviour the spec states gets a failing test that names that requirement, then the
fix. Behaviour the spec gets wrong or leaves out goes back to step 2, Specify.

The skill has the details: ID and version rules, and how each language names a requirement in a test.

## Spec format

- **One spec per feature, not per project.** A feature whose code spans several projects (API, business logic, UI)
  still has one spec.
- All specs live in `specs/` at the solution root, in subfolders if that helps. A spec is any `<feature>.spec.md` file
  there. Other Markdown files are not specs.
- `Version: <major.minor.patch>` and `Status: Draft` or `Approved` at the top.
- `## Change log` with one entry per version: `- 1.2.0 (2026-12-02): Added TODO-004.`
- One `### <ID> <title>` heading per requirement, for example `### TODO-004 A to-do can have a due date`. IDs are a
  prefix, a hyphen and a number, are unique across the solution, and are never reused.
- `Verified: manual` in a requirement's section when no automated test can prove it.
- While a feature is being built, `<feature>.plan.md` next to its spec holds the plan and the task checklist, so work
  can carry on in a later session. It is deleted when the feature is done.

## Updating a spec

An update follows the same steps as a new spec: the developer asks, the agent changes the spec, sets
`Status: Draft` and stops for review, then plans, writes the tests and the code, and runs the checks.

| Change | Version | IDs | Tests and code |
|---|---|---|---|
| Add behaviour | Minor (`1.2.0` to `1.3.0`) | A new ID, the next free number | A new test, then the code |
| Change behaviour | Major (`1.3.0` to `2.0.0`) | Same ID, text changed | Update the test, then the code |
| Remove behaviour | Major | Requirement deleted; its ID is never reused | Delete its test, or the check fails |
| Wording only | Patch (`1.3.0` to `1.3.1`) | Unchanged | None; the agent stops after the spec |

Every version gets a change-log entry naming the IDs, for example `- 1.3.0 (2026-12-02): Added TODO-006.`
Git keeps the earlier versions.

A bug fix needs no spec change when the spec already states the right behaviour: the agent writes a failing test
that names that requirement, then fixes the code.

## Coding standards

The spec says what the code does; a coding standard says how it is written. Keep standards out of the specs and the
skill:

- Enforce what a tool can check, such as formatting and naming, with `.editorconfig` and analyzers, so a violation
  fails the build.
- Give the agent the rest as a rule file in `.claude/rules/`. A rule with `paths` loads only when Claude reads or edits
  a matching file, so a C# standard costs nothing while it works on Python.

For example, `.claude/rules/csharp.md` points at the team's C# standard instead of copying it:

```markdown
---
paths:
  - "**/*.cs"
---

# C# coding standard

Before writing or changing C# code, read `docs/coding-standard-csharp.md` and follow it.
```

The sample has a short one with the rules written in: `sample/.claude/rules/csharp.md`.

## Use it in a project

1. Copy `.claude/skills/sdd/` and `.claude/skills/commit/` to the solution's `.claude/skills/`.
2. Copy `CLAUDE.md` to the solution root. If the solution already has one, add the kit's lines and sections to it.
3. Optionally, add a rule file per language to `.claude/rules/`, as under Coding standards.

The agent writes the specs and runs the check. To run the check yourself, for example in CI, run it from the solution
root with every test folder:

```powershell
& .claude\skills\sdd\check-specs.ps1 -Tests test\Api.Tests, test\Web.Tests
```
