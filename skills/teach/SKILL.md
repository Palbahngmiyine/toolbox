---
name: teach
description: Explain a change or subsystem from its code and its record so the user can make the merge decision. Invoke with /dolpa:teach. Not for writing or changing code.
disable-model-invocation: true
---

# Teach

Use this for `/dolpa:teach <pull request, diff, path, or subsystem>`. The goal is that the user understands the work well enough to say what changed and why, and to make the merge decision themselves. Teach changes nothing: no edit, commit, or comment.

## Aim

Pick the two or three things the user should come away understanding. Choose them from why they are asking, such as about to merge, reviewing, debugging, or new to the area, and from what they already know, both read from the conversation. Skip what they plainly know. Put the depth where their question is.

## Gather

- **How it works:** read the code read-only. Start at the diff or the entry point and follow one real input through it to its result. Start a fresh read-only subagent only when the area reaches well beyond the files already loaded; give it the question and ask for the path of one input, with `file:line` for each step.
- **Why it is this way:** read the record, not the code: the commits and pull requests that introduced the target and each later change, their review comments, the linked issue, and the spec lines. Cite what the authors wrote. Mark your own inferences as inferences, and say what the record does not answer.

## Explain

- Open with the smallest complete answer, two to four sentences, then stop and let the user lead. Add a layer only when they ask or answer.
- Start from a plain definition: name the thing by its common name and say what it is in general terms. Then tie it to this case, then trace one input through it, then say why it is built this way and not the obvious alternative, then the cases where it surprises.
- State the mechanism, not a metaphor or a preview of what is coming. Give each concept one name and keep it. Write in the user's language and keep identifiers as they are.
- Show the real thing when it is faster than words: the diff lines or code with `file:line`, or a command and its output.
- For three or more moving parts, draw a short series instead of one diagram: each redraws the last and adds one part, so the user sees the system assemble. One simple point needs no figure.
- Keep the hedges from Gather as findings. Do not turn an inference into a fact while rewording.
- Reply with the explanation itself, never a report of what was read or done.
