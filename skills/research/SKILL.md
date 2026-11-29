---
name: research
description: Answer the questions a goal is waiting on from primary sources, and return the answer, the user's next action, and a citation per claim, without drifting off the goal. Use when a decision or action is blocked on an external fact, or to cut research already done back to its goal. Not for a fact one search settles, for producing study material, or for a choice that is the user's to make.
---

# Research

Research exists to unblock one goal. It fails by volume: reading that grows past what the goal needs, or material produced in place of the action the goal requires. Every step below is measured against the goal, not against the topic.

It runs on its own, in any directory, with no work item or pull request. Inside `dolpa`, the line calls it from Intake, Spec, or architecting, and the result goes where the item lives. Repository instructions outrank this skill.

## Goal Card

Write this before any reading and show it to the user in five lines or fewer:

- **Goal:** the outcome, stated the way the user would check it is done, with its date when one exists.
- **Decision:** the one choice or action waiting on the answer, and who takes it.
- **Questions:** one to three narrow questions. Each says which answer would pick which option.
- **Premises:** what the request takes for granted, such as "this version supports X" or "what I already know covers this".
- **Budget:** the user's limit, else about ten primary sources.

Fill what the conversation already says; ask once, in one message, only for what is missing. If no decision or action waits on the answer, say so and stop. If an earlier run for this goal left a next action that was not taken, say so first and ask whether to take it instead of reading more. When the goal is to learn or practice something, research does not replace the practice: answer only what blocks the next practice step.

Check the premises first, cheapest first, including the user's own records when the conversation or repository has them. A premise that fails is reported before anything else, and the questions are rewritten from it.

## Read

- Hand the reading to one fresh subagent so this session's context stays clean. Its whole brief is the card, the source rules below, and the output format. Tell it that it is the reader: it does the reading itself, starts no agent, and invokes no skill. When this skill already runs inside a subagent, read directly.
- Use primary sources: the official documentation for the version in use, source code, specifications, first-party API responses, and the user's own data. A secondary write-up may point to a primary source; it is never cited as one. Record the version or date each source describes.
- Tag every finding with the question it answers. A finding that answers none goes to Parked as one line and is not followed further.
- A question found mid-way joins the card only if its answer could change the decision, and then it replaces one so there are still at most three. Tell the user which.
- Stop as soon as the decision on the card can be made, even with a question still open, or when each question has a cited answer, or the budget is spent. Coverage is not a reason to continue. A question still open is reported with what would answer it.

## Check

- This session, not the reader, opens two citations at random, or every citation when there are fewer. Each must land on the thing itself, a documentation section or a source line, not on a summary of it. A citation that fails removes its claim or marks it unverified.
- Label each claim as stated by the source, observed by running something, or inferred. Report conflicting sources side by side with their versions; do not average them.

## Output

Answer in chat, in this order, in about 40 lines or fewer. The length follows the decision, not the topic.

1. **Answer:** the decision on the card, in one or two sentences, with how sure and why.
2. **Next action:** the one step the user takes next, by their own hand, small enough to start today.
3. **Evidence:** per question, the answer and its citation (URL and section, or `file:line`).
4. **Open:** failed premises, unanswered questions, and each `NOT_RUN(reason)`.
5. **Parked:** tangents, one line each, not researched.

Do not produce study notes, translations, summaries of whole documents, or pages. Write a file only where the repository already keeps such notes or the `dolpa` item needs it; date it and name the versions, because it describes one day.

## Refocus Research Already Done

When the input is a note, a file, or a list of links, build the card with the user first. Then sort the material into three groups: answers a question, parked, and unsupported by a primary source. Return the output above from the first group alone, plus what is still missing to decide. Do not rewrite or extend the material.

## Stops

- Ask the user when the goal or the decision cannot be stated, when a source needs payment, a login, or credentials, or when the answer is a value choice rather than a fact.
- Inside `dolpa`, a finding that contradicts a requirement stops the item as a Decisions case in that skill.
