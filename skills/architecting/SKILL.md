---
name: architecting
description: Fix the shape of work that adds or moves state, a module boundary, or a public interface before any code. It traces state owners, sketches two shapes, picks by tiebreaks, and records the loser. Invoke with /dolpa:architecting; the dolpa line's Spec state reads it too.
disable-model-invocation: true
---

# Architecting

Use this for `/dolpa:architecting <item>`, and in the Spec state of the line in `${CLAUDE_SKILL_DIR}/../dolpa/SKILL.md`, before writing a design note for work that adds or moves state, a module boundary, or a public interface. A change that stays inside one function needs no design note. Repository instructions and the user's standing approvals outrank this file.

The point is to fix the shape before code exists, when changing it costs a few lines of the note instead of a fix cycle.

## Trace

- List every module, process, table, and external system the change touches, each with the one file or command that shows it. Find them by search from the item's named files; do not read whole directories.
- Name each piece of state the change reads or writes and who owns it today.
- An external fact the design depends on, such as how a third-party API behaves or what a version supports, goes to `/dolpa:research` first. Do not design on a remembered fact.

## Sketch

Write two shapes that differ in substance, not in naming: a different owner for some state, or a different boundary. Each one has, in at most 30 lines and no implementation code:

- types and signatures,
- module boundaries and the one owner of each piece of state,
- one line tracing the main input through them,
- the riskiest assumption, with one command that would disprove it.

If only one workable shape exists, write it and say in one line why the other candidate fails.

## Pick

Pick by these tiebreaks in order: each piece of state has one owner, each task has one way to do it, callers need to know least, and the shape is cheapest to reverse. Run the riskiest assumption's command for the winner before writing it down. If it fails, take the other shape or go back to Trace. A choice that falls under the line's Decisions goes to the user as that section says.

Escalate to arena instead of picking alone only when both hold: the two shapes stay close after the tiebreaks, and reversing the choice after merge is expensive, such as a schema, a public API, or a protocol. Inside the line, read `${CLAUDE_SKILL_DIR}/../arena/SKILL.md` as the line says. Run alone, stop and ask the user to run `/dolpa:arena <decision>`, because arena's settings load only when it is invoked.

## Record

- The winning shape goes in the spec's design note, and the acceptance tests are written from it.
- The losing shape becomes one of the pull request's decisions made on the user's behalf, with the spec line that reverses it.
- When implementation needs a workaround the shape did not foresee, and the same kind of workaround appears a second time, stop patching. Send the item back to Spec and redo this file with what the workarounds showed.
