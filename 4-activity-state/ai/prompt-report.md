# Prompt Report: Lab 4 - Process / Behavior

## Model and environment

| Parameter | Value |
| --- | --- |
| Model | Not exposed by the session |
| Interface | Copilot SDK in VS Code |
| PlantUML | 1.2026.10, invoked locally via its Java JAR |

## Input materials

The user specified [CLAUDE.md](../../CLAUDE.md), [README.md](../../README.md), Task 2 use cases and requirements, Task 3 specification, audit, Scenarios 01-04 sequence diagrams, and all Task 3 iterations as source material.

## Prompt in full

```text
You are completing Lab 4 (Process / Behavior) of the SMRA course, Rent-a-Gig domain. Work in its respectible branch, with all deliverables in the folder 4-activity-state.  Do not open a pull request, push and report. After all the questions are resolved, I am walking away from the computer.

Assignment: describe a business-process in a single exact form.

Read first: CLAUDE.md, README.md, 2-use-case/use-cases.md, 2-use-case/requirements.md, 3-sequence/spec.md, 3-sequence/audit.md, 3-sequence/diagrams/scenario-01..04, 3-sequence/iterations/* (including erDiagram.mmd, scenarios.feature, requirements-update.md, use-cases-update.md).

Decisions made:
1. Form: exactly one PlantUML activity diagram (.puml source plus a render in render/ generated from it by running plantuml). No second notation.
2. Process: UC-MUS-001 Sign Up for Event. One canonical diagram covers the outcomes of Scenarios 01-04 of 3-sequence/spec.md (success, duplicate, capacity reached, unique-constraint race). The atomic capacity-aware creation is one action with its outcomes, cross-request concurrency is described in prose, not drawn.
3. Granularity: technical, layer level. Swimlanes are the acting sequence-diagram participants (Musician, WebClient, SignupController, SignupService, NotificationService, Email Service). Repository calls appear as actions in the calling layer's lane unless you find a reason otherwise. Every inter-lane message must map to a message in the sequence diagrams (or in the iteration diagram from item 5).
4. Email delivery policy for Signup creation (new, differs from UC-MUS-010 cancellation): a Signup is never rolled back because of an email problem. If Email Service returns a failure or does not answer in time (timeout counts as failure, do not invent a timeout value, name it as a parameter), record the email Notification with status failed and keep the Signup. Record exactly one email Notification per Signup, with the final outcome. The site Notification is recorded in the parallel branch (fork/join) independently of email. The Musician's confirmation is unaffected.
5. Because item 4 goes beyond sequence Scenario 01, create a focused iteration under 4-activity-state/iterations/ instead of editing Lab 3 files: requirements/use-case delta, Gherkin scenario(s) for email failure and retry, one sequence diagram for it (.mmd), and an ADR (MADR, pros/cons) comparing: roll back the Signup, retry then keep Signup, keep Signup without retry.

Deliverables:
- The .puml and its render. State honestly whether plantuml actually ran and what it reported.
- audit.md: completeness of transitions, reachability, correctness of conditions (guards mutually exclusive and exhaustive), fork/join balance, a table of every message with sender, receiver, and what the process does without a response, reconciliation with the UC (Task 2) and with the sequence diagrams (Task 3), the top-3 real discrepancies. Do not invent discrepancies.
- iterations/ and adr/ as in item 5.
- ai/prompt-report.md in the same structure as Lab 3's: this prompt in full, then any clarifying questions and answers verbatim.

Boundaries:
- Do not change original Lab 1-3 files.
- You are not the source of decisions. Work through non-blocking gaps by labelling them ASSUMPTION, stop and ask only when a gap blocks the work.
- Success criteria: at least one branch, at least one parallel branch, at least one sent message with the reaction to a response and to its absence shown, and consistency with UC and Sequence.
```

## Clarifying questions and answers

No clarifying questions were asked; the prompt supplied decisions for the process scope and instructed that non-blocking gaps be labelled as assumptions.
