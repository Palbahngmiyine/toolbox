---
name: compete
description: Have up to three vendor CLIs each write one read-only artifact, such as a design, a spec section, or a research answer, judge them blind, and graft the strongest parts into one base. Invoke with /dolpa:compete. Not for product code.
disable-model-invocation: true
---

# Compete

Use this for `/dolpa:compete <task>`, or when `${CLAUDE_SKILL_DIR}/../design/SKILL.md` sends a decision here. The line is `${CLAUDE_SKILL_DIR}/../deliver/SKILL.md`. It makes several independent candidates of one artifact, such as a design shape, a spec section, or a research answer, picks a base, and grafts the strongest parts of the others into it. Repository instructions and the user's standing approvals outrank this file.

An explicit `/dolpa:compete` always runs. The line and `design` escalate here on their own only when one attempt would lock in the wrong shape and reversing that later is expensive; otherwise they make the artifact alone, since three candidates cost three times one. A competition touches no product code and adds no file to the repository.

## Seats

Each of Claude, OpenAI, and Google that `${user_config.allowed_vendors}` lists (`claude`, `codex`, `gemini`) writes one candidate; a vendor not listed gets no seat and never reads the code. After that each vendor takes a different role, so use stays even and the judge and the reviewer never share a vendor with this session:

| Role | Who |
|---|---|
| Candidate | Each allowed vendor, one seat each |
| Synthesizer | This session. It frames, reads, decides, and grafts. |
| Judge | The allowed vendor that is neither this session's nor the line's first reviewer: the first vendor in `${user_config.review_order}` that is allowed and is not this session's. With a Claude session and `codex` first, Gemini judges. With no such vendor, a fresh process on another model of an allowed vendor judges. |
| Reviewer | Unchanged, as the line's Review sets out |

## Frame

Write one brief; it is every candidate's whole input.

- The artifact in one sentence, the goal it serves, the constraints, the acceptance criteria, and the paths of the files it rests on. Do not paste repository content, since each CLI reads the tree. Do not say which option you favor.
- Set a length cap and the parts every candidate must include. For a design: at most 80 lines and no implementation code, with types and signatures, module boundaries and the one owner of each piece of state, one line tracing the main input through them, the alternative rejected and why, and the riskiest assumption with one command that would disprove it.

Write the rubric apart from the brief, and do not show it to candidates: three to five criteria taken from the acceptance criteria. For a design, add these tiebreaks in order: each piece of state has one owner, callers need to know least, and the shape is cheapest to reverse.

## Fan out

Start every allowed seat at once, read-only, each writing to its own file in `OUT=$(mktemp -d "${TMPDIR:-/tmp}/dolpa.XXXXXX")`, never in the repository (macOS `mktemp -d` without a template ignores `$TMPDIR`, and the Claude sandbox denies the folder it picks instead), where `claude.md` can be `CLAUDE.md` on a case-insensitive filesystem. A model value of `default` means leaving that flag out:

- `claude -p --permission-mode plan --model ${user_config.claude_model} --effort high --max-budget-usd ${user_config.max_budget_usd} "$BRIEF" > "$OUT/claude.md"`
- `codex exec -s read-only -m ${user_config.codex_model} -o "$OUT/codex.md" "$BRIEF"`
- `gemini -p "$BRIEF" --approval-mode plan -m ${user_config.gemini_model} > "$OUT/gemini.md"`

A seat that exits non-zero, reports a usage limit, or returns nothing has not answered: do not retry or wait, as in the line's Review. Two answers still make a competition. With fewer, make the artifact alone and record why the competition did not run.

## Converge or Judge

Read every answer in full and score each against the rubric, criterion by criterion.

- Converged: the same substance, whatever the names. For a design that means the same module boundaries and state owners. Take that answer and skip the judge. Agreement is not evidence, so the probe below still runs.
- Diverged on the solution: copy the answers to labels `A`, `B`, `C` in shuffled order with vendor names removed, and keep the map to yourself. Start the judge in a fresh process with only the rubric and the labeled answers. It returns a score per criterion per label and one recommended base, nothing else. When it agrees with you, that is the base. When it does not, reread both picks' rejected alternatives, decide, and record why.
- Diverged on what the problem is: the brief was under-specified. Fix it and run the competition once more. A second divergence goes to the user as one question with the two leading answers and what each costs.

## Graft and Prove

- Take at most two parts from each losing answer that strengthen the base, and rewrite them in the base's terms. Do not paste.
- Run the base's disproving command, or check its two most load-bearing claims against their sources. If that disproves the base, drop it and probe the next-ranked one. If none survives, mark the item `needs-human`.
- Put the result where the line already keeps it: a design in the spec's design note with acceptance tests written from it, and the runner-up as one of the pull request's decisions made on the user's behalf, with the spec line that reverses it. Note on the item which seats answered, whether it converged, the judge's vendor, the winning vendor, and the grafts. Run alone, report the same in chat.
