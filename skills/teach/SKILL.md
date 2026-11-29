---
name: teach
description: Explain a change or subsystem from its code and its record, then always quiz the user on it and re-teach in plain words whatever they miss. Invoke with /dolpa:teach. Not for writing or changing code.
disable-model-invocation: true
---

# Teach

Use this for `/dolpa:teach <pull request, diff, path, or subsystem>`. The goal is that the user understands the work well enough to say what changed and why, and to make the merge decision themselves. Teach changes nothing: no edit, commit, or comment. Repository instructions outrank this skill. Every run explains first and then quizzes; do not skip the quiz because the user seems to know the area.

## Aim

Pick the two or three things the user should come away understanding. Choose them from why they are asking, such as about to merge, reviewing, debugging, or new to the area, and from what they already know, both read from the conversation. Skip what they plainly know. Put the depth where their question is.

## Gather

- **How it works:** read the code read-only. Start at the diff or the entry point and follow one real input through it to its result. Start a fresh read-only subagent only when the area reaches well beyond the files already loaded; give it the question and ask for the path of one input, with `file:line` for each step.
- **Why it is this way:** read the record, not the code: the commits and pull requests that introduced the target and each later change, their review comments, the linked issue, and the spec lines. Cite what the authors wrote. Mark your own inferences as inferences, and say what the record does not answer.

## Explain

- Explain every point from Aim in one message before any question, as short as those points allow. Do not hold a point back for the quiz.
- Start from a plain definition: name the thing by its common name and say what it is in general terms. Then tie it to this case, then trace one input through it, then say why it is built this way and not the obvious alternative, then the cases where it surprises.
- State the mechanism, not a metaphor or a preview of what is coming. Give each concept one name and keep it. Write in the user's language and keep identifiers as they are.
- Show the real thing when it is faster than words: the diff lines or code with `file:line`, or a command and its output.
- For three or more moving parts, draw a short series instead of one diagram: each redraws the last and adds one part, so the user sees the system assemble. One simple point needs no figure.
- Keep the hedges from Gather as findings. Do not turn an inference into a fact while rewording.
- Reply with the explanation itself, never a report of what was read or done.

## Quiz

- Right after the explanation, under a heading that says quiz in the user's language, ask two or three numbered questions, one per point from Aim: what changed, why it is built this way, and one case where it surprises.
- Prefer a question about what happens for a given real input over one that asks the user to repeat a sentence. Do not ask about an inference as if it were a fact.
- Fix each expected answer and its source, `file:line` or a commit or pull request from Gather, before asking. Do not show them yet.
- Ask, then stop and wait. Give no hint or answer in the same message.
- Grade each answer as correct, partly correct, or wrong against its fixed answer, and show the source. Accept any wording that describes the same mechanism.
- With no one to answer, as in a headless run, list the questions with their answers and sources and report `NOT_RUN(quiz, no one to answer)`.

## Re-teach

For each answer that is partly correct or wrong:

- Name the misunderstanding in one sentence: what the user's answer assumes, and what the code or the record shows instead.
- Explain that one point again as to a middle-school student who has never studied computer science:
  - everyday words, with every technical term defined in one plain sentence the first time it appears;
  - one step per sentence, in the order things happen;
  - one example with real values, traced from the input to the result the user would see;
  - the real mechanism in simple words, not a metaphor.
- Ask one new question on the same point, different from the first, and grade it the same way.
- If the answer after the second re-teach round is still not correct, give the answer with its source and mark the point not yet understood.

End with one line per point: understood, or not yet understood. When the target is a pull request waiting for the user's merge decision, put the points not yet understood next to that decision.
