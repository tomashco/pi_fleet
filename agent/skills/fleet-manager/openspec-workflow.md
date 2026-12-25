# OpenSpec requirements workflow

Use OpenSpec when a change alters a repository's behavior and the requirements are worth
reviewing before code exists: new features, changed behavior, or a design the operator wants
to approve first. Small fixes, refactors that preserve behavior, and chores stay on the normal
brief-and-PR flow without a spec.

## Authority and boundaries

- GitHub Issues remain the authority for OKR, KR and Item planning and status. An OpenSpec
  change starts from an existing Item issue: link that issue in the proposal; do not copy
  planning or status into the spec.
- OpenSpec tracks behavioral requirements: what the system must do, as change proposals and
  delta specs.
- No two-way sync between issues and specs, no bulk migration of historical docs, and no
  generated agent skill folders committed to a repository. A target repository keeps only the
  OpenSpec change files it needs.

## Context discipline

Workers start from the GitHub Item and the named OpenSpec change for the task, not by
scanning the repository's spec directories. Documentation in those directories grows well
past what a single task needs, and loading it wholesale displaces the code and requirements
the worker actually has to reason about.

- Start with the Item issue and the named OpenSpec change.
- Use `openspec status` and `openspec instructions` to locate the relevant artifacts for
  that change instead of listing or reading directories by hand.
- Read only the current change, the capability specs it affects, and the code needed for
  the task.
- Do not bulk-read `openspec/specs`, `openspec/changes/archive`, or unrelated proposals.
- Read archived changes only when the task requires historical research, and only the
  specific archives that research needs.

This keeps the working context small so the agent reasons about the current change and its
code, rather than overloading its context with documentation from every other change.

## Lifecycle

1. **Start from an Item issue.** The work begins from a GitHub Item issue. The proposal links
   it; the issue stays the planning and status record.
2. **Explore, without code edits.** A worker performs exploratory analysis of the current
   behavior and code and reports what it found. No code edits in this step.
3. **Discuss architecture and requirements.** The manager discusses architecture and
   functional requirements with the operator. Workers ask the operator about ambiguities before
   proposing a design or spec, instead of inventing an answer.
4. **Create the OpenSpec change.** A worker writes the change with a proposal, delta specs for
   the affected capabilities, task list, and an optional design document when the decision
   needs one.
5. **Operator approval gate.** The operator must approve the plan before implementation starts.
   Approval of the proposal is approval to implement those tasks, not to merge.
6. **Implement and review.** A worker implements the approved tasks, keeps the delta spec
   current whenever behavior changes during implementation, and verifies the result. It then
   opens a PR containing the code and the OpenSpec change together and requests independent
   review. OpenSpec changes ship in the same PR as the code they describe.
7. **Resolve review before merge.** Review findings are resolved and checks are green before
   the operator merges. The operator merges; the worker does not.
8. **Archive immediately after merge.** As soon as the implementation PR merges, a worker
   archives the change and opens a small archive PR for prompt review and merge. Main's specs
   lag the implementation until that archive PR merges: the code is live on main while the
   archived spec and updated capability specs are still pending.

## Validation

- `openspec validate --all --strict` is the deterministic validation step for every OpenSpec
  change, run before review and again with the archive change.
- Target repositories also run their own test, lint and format commands; OpenSpec validation
  does not replace them.

## Fleet notes

- Outward actions follow the manager doctrine: a brief must explicitly authorize the push and
  the PRs for this task. Without that authorization the worker leaves the branch ready and the
  operator performs the outward steps.
- Delegate exploration, spec authoring, implementation, and the archive PR as bounded tasks;
  keep the approval conversations with the operator in the manager session.
