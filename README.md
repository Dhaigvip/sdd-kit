# sdd-kit

A small kit for spec-driven development: the spec says what the system does, every change starts as a reviewed spec
change, and every requirement is proven by an end-to-end test that names it.

## Contents

| Path | What it is |
|---|---|
| `.claude/skills/sdd/SKILL.md` | The process, as a Claude Code skill |
| `.claude/skills/sdd/spec-template.md` | A new spec |
| `.claude/skills/sdd/check-specs.ps1` | Checks that specs and tests line up; the agent runs it |

## The process

1. **Specify.** Change the spec: requirements, version, change log. Review it before any code.
2. **Plan.** Approach, files, risks and small tasks. Review it.
3. **Implement.** For each task, the end-to-end test that names the requirement first, then the code.
4. **Verify.** The agent runs the tests and the spec check.

A bug or review comment against behaviour the spec states gets a failing test that names that requirement, then the
fix. Behaviour the spec gets wrong or leaves out starts again at step 1.

The skill has the details: ID and version rules, and how each language names a requirement in a test.

## Spec format

- **One spec per feature, not per project.** A feature whose code spans several projects (API, business logic, UI)
  still has one spec, in `specs/` at the solution root. A feature inside one project may keep its spec in that project.
- A spec is any `<feature>.spec.md` file under the solution root. Other Markdown files are not specs.
- `Version: <major.minor.patch>` and `Status: Draft` or `Approved` at the top.
- `## Change log` with one entry per version: `- 1.2.0 (2026-12-02): Added TODO-004.`
- One `### <ID> <title>` heading per requirement, for example `### TODO-004 A to-do can have a due date`. IDs are a
  prefix, a hyphen and a number, are unique across the solution, and are never reused.
- `Verified: manual` in a requirement's section when no automated test can prove it.

## Use it in a project

1. Copy `.claude/skills/sdd/` to the solution's `.claude/skills/sdd/`.
2. Add to the solution's `CLAUDE.md`: `Every behaviour change follows the sdd skill.`

The agent writes the specs and runs the check. To run the check yourself, for example in CI, run it from the solution
root with every test folder:

```powershell
& .claude\skills\sdd\check-specs.ps1 -Tests test\Api.Tests, test\Web.Tests
```
