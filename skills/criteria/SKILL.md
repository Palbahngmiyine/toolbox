---
name: criteria
description: Settle quantitative acceptance criteria for one work item with the user before any code. Each criterion has a metric, a baseline measured now, a target the user picks, and the command that checks it. Invoke with /dolpa:criteria; the dolpa line's Intake and parallel's Slice read it too. Not for choosing a design or for an item whose criteria are already measurable.
disable-model-invocation: true
---

# Criteria

Use this for `/dolpa:criteria <item>`. It also runs in the Intake state of the line in `${CLAUDE_SKILL_DIR}/../deliver/SKILL.md` when an item has no measurable criteria, and in the Slice of `${CLAUDE_SKILL_DIR}/../parallel/SKILL.md` for every item before a worker starts. Repository instructions and the user's standing approvals outrank this file.

The model measures and proposes; the user picks every target. A threshold is a value choice, not a fact, so the model never fixes one alone, and an item whose criteria are already measurable passes through without a question.

## Criterion

Each criterion is one row of this table:

| Field | Holds |
|---|---|
| Metric | What is counted, timed, or checked, with its unit |
| Command | One command, run from the repository root, that prints the value or exits 0 when the criterion holds |
| Baseline | The value on the base commit, from running the command now |
| Target | The pass rule as a comparison, such as `p95 <= 200 ms`, `count == 0`, or `exit 0` |
| Source | Who set the target: the user, a requirement line, or a repository limit |

Below the table, list what is out of scope, one line each. Performance or cost work adds a stop condition: the number of attempts or the spend after which the item stops with the target unmet.

## Measurable

- A criterion is measurable when its command, run twice on the same commit, gives the same verdict, and someone other than the author can run it.
- Turn an adjective into the number or check it stands for: "fast" into a timed percentile, "clean" into a linter count, "small" into changed lines or bytes. When more than one fits, ask which the user meant.
- A metric that varies between runs, such as a benchmark, names its run count and statistic in Metric, such as the median of five runs, and the target leaves room for that noise.
- What no command can check, such as how a screen feels or whether a document reads well, becomes a yes or no judgment. Its row names who judges, what they look at on the head, such as a screenshot or a rendered page, and the question they answer. Keep at most two such rows per item; more means the outcome is not understood yet.

## Draft

- Read the item and the files it names. Write one criterion per outcome the user would check, at most seven; more means the item needs slicing.
- Take each command from what the repository already runs: tests, linters, builds, benchmarks, CI steps. A criterion with no such command becomes an acceptance test in the Spec state, and its command runs that test.
- Run every command on the base commit, sending output to a file. Record the value, or `fails` for a test of behavior that does not exist yet. A command that cannot run now gets `NOT_RUN(reason)`; never write an estimate as a baseline.
- For each target, prepare two or three options from the baseline, such as keeping the current value, a stated improvement, and a limit the requirement or repository already sets, each with what it costs to reach.

## Ask

- Ask every open target and scope question in one batch, with the question tool when one exists. Each question names the metric, the measured baseline, and the options with their costs; put the one you would pick first and say why.
- An answer in words, such as "faster" or "cleaner", goes back through Measurable. Do not record it as a target.
- After the answers, show the whole table once and ask for one confirmation. After three rounds without agreement, record the open criteria and mark the item `needs-human`.
- With no one to answer, as in a parallel worker or any headless run, pick no target. Record the drafted table with each open target as `needs-human`, mark the item `needs-human`, and stop that item.

## Record

- Write the confirmed table where the item lives: the spec's task, the issue body, or the pull request description for a plain request. Create no tracking file.
- The line uses the table as its acceptance criteria verbatim: Spec writes acceptance tests from it, and the reviewer, the mediator, and a competition's rubric receive it unchanged.
- A target changes only with the user's yes, recorded on the item with the reason. The implementing session never relaxes a target to pass; it sends the item back to Spec, as with acceptance tests.
- Before marking the item done, run each command on the head and report it as `PASS(metric, value)` or `FAIL(metric, value, target)`.

## Stops

- A criterion that contradicts another requirement or the user's stated intent is a Decisions case in the line.
- Ask the user when measuring a baseline needs production data, credentials, a paid service, or a deploy.
