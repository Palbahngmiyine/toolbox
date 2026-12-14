---
name: deliver
description: Take one work item, such as a spec task, an issue, or a plain request, from spec to a merged pull request on a minimal token budget, with deterministic gates first, one independent review per green head, and the user asked only for critical decisions. Invoke with /dolpa:deliver; the plugin's other commands are /dolpa:parallel, /dolpa:criteria, /dolpa:design, /dolpa:compete, /dolpa:teach, /dolpa:research, and /dolpa:improve. Do not use for reviews of someone else's PR or single edits.
disable-model-invocation: true
---

# Deliver

Run one work item through a fixed line. Repository instructions and the user's standing approvals outrank this skill; where they are silent, this skill decides. Without a standing merge approval for the repository, stop at a reviewed, green pull request. A work item is whatever the repository already tracks: a task in a spec, an issue, or a request made in the conversation. Do not create issues, labels, or tracking files in a repository that does not use them.

## Commands

Each command is a skill in the `dolpa` plugin. Only `research` can be called by the model; when the line needs another one, read `${CLAUDE_SKILL_DIR}/../<name>/SKILL.md`, where `<name>` follows `dolpa:`. A file read this way shows `${...}` unreplaced: there, `${CLAUDE_SKILL_DIR}` is that file's own directory, and each `${user_config.KEY}` is the value this file gives, with `claude_model` set to `${user_config.claude_model}` and `agy_model` to `${user_config.agy_model}`. After about ten merged items, suggest `/dolpa:improve` once.

| Command | Use |
|---|---|
| `/dolpa:deliver <item>` | One work item through the line |
| `/dolpa:parallel <work>` | Work too large for one item, run as parallel lanes |
| `/dolpa:criteria <item>` | Quantitative acceptance criteria settled with the user; Intake reads it too |
| `/dolpa:design <item>` | Fix the shape before code; the Spec state reads it too |
| `/dolpa:compete <task>` | Independent candidates of one artifact, for a choice expensive to reverse |
| `/dolpa:teach <target>` | Explain a change, then quiz the user on it |
| `/dolpa:research <question>` | An external fact a goal is waiting on; also runs alone |
| `/dolpa:improve` | Improve the line itself; never during an item |

## Line

| State | Work | Exit |
|---|---|---|
| Intake | Check the item for acceptance criteria and scope, with a template or script where one exists. When a criterion has no command and target, settle it per `${CLAUDE_SKILL_DIR}/../criteria/SKILL.md`. An external fact it waits on goes to `/dolpa:research`. | Each criterion with a command, a measured baseline, and a target, and a list of what is out of scope |
| Spec | Write the requirement, the design note per `${CLAUDE_SKILL_DIR}/../design/SKILL.md`, tasks, and failing acceptance tests. | Item ready to implement |
| Implement | One task, one fresh session, one branch. | Required local checks pass, PR opened |
| Verify | CI only. No model. | Every required check is green on the head |
| Review | One isolated reviewer reads the diff, as Review below sets out. | No blocking finding on the current head |
| Merge | Merge, delete the branch and its worktree, then check the deployed change. | Check recorded, item marked done |

Record the state where the item lives, so any session can resume it without earlier conversation: the task's status in the spec's task list, labels on an issue (`ready-to-spec`, `ready-to-implement`, `needs-info`, `needs-human`), or the pull request description for a plain request. Scale each state to the item, and skip one that has nothing to do with one line saying why. An item that cannot advance is marked `needs-human` there with the blocker named; continue with other items. When an item is split across stacked pull requests, the parent item lists each slice in one line with its state, built with `gh pr list` and no model. The user follows that list, not each slice.

## Start Conditions

- Ask every open question in one batch before implementing. When a request reverses a decision settled earlier in the item, confirm once before acting on it.
- Look for existing work on the item first: `gh pr list --state open --search "<item id or key words>"` and `git branch --all --list "*<item id>*"`. Resume it instead of opening a second branch.
- Keep at most two items in progress per repository unless the user set another limit. One worktree holds one item; never reuse it for a different one.
- Slice a task in the Spec state so its diff outside tests stays under about 400 changed lines, unless the repository sets another limit. A task that cannot be sliced says why in the item.
- Performance or cost work needs its criteria, stop condition included, per `criteria` in the item. Test one hypothesis per pull request, and revert it when the measurement gets worse.
- When the user's own instructions set working hours or a weekly item cap, start new work only inside them. Outside them, record the request where the repository tracks work and do not implement it unless the user states why it is urgent; record that reason with it.

## Token Rules

- One work item per session. Start it fresh; do not carry another item's conversation.
- Load only the item, its spec section, and the files it names. Locate anything else by search, not by reading directories.
- Never ask a model what a compiler, linter, test, `git`, or `gh` can answer.
- Keep tool output out of context. Send check output to a file and read the summary; on failure read only the failing section.
- Do not review a red head. Classify the failure before spending a fix cycle. A failure in code the diff does not touch means a stale base, so update from the base. A flake gets one `gh run rerun <id> --failed`, never a second. Only a failure in the diff's own code is a fix cycle.
- No fan-out by default. `${CLAUDE_SKILL_DIR}/../compete/SKILL.md` runs only when one attempt would lock in the wrong shape and reversing it later is expensive.
- Route by need. Raise the model or effort only after a failed attempt, and say why.

  | Work | Model | Effort |
  |---|---|---|
  | Spec, critical decision | strongest | high |
  | Implementation, review | mid-tier | medium |
  | Rename, format, conflict merge, log triage | smallest, or a subagent on it | low |

- Wait without spending turns: block once on `gh pr checks <n> --watch --fail-fast >/dev/null`, then read `gh pr checks <n>` once. Cap unattended runs, for example `claude -p --model <m> --effort <e> --max-budget-usd ${user_config.max_budget_usd}`.
- Stop after three fix cycles on one item. Mark it `needs-human` and report the blocker, with a mediator verdict per open finding from `references/mediator.md`; do not restart the count.

## Review

- The reviewer is a separate process or a fresh subagent working in a checkout of the head with no uncommitted changes. Never a fork or a continuation of the authoring session. One completed review per head.
- Run only vendors in `${user_config.allowed_vendors}`, this session's own included; when none of them works, mark the item `needs-human`. Skip the vendor the item records as its competition judge while another allowed vendor works. Take the first reviewer that works, in this order: other vendors' CLIs in the order `${user_config.review_order}`: `codex exec -s read-only -m ${user_config.codex_model} -o "$OUT/review.md" "$BRIEF"`, `gemini --approval-mode plan -m ${user_config.gemini_model} -p "$BRIEF" > "$OUT/review.md"`, or `cursor-agent -p --output-format text "$BRIEF" > "$OUT/review.md"`, which can write, so only in a throwaway worktree; then the author's vendor on a different model, such as `claude -p --model <other> "$BRIEF"`; then the author's own model in a fresh process. `OUT=$(mktemp -d)`, outside the repository. Not `codex review --base`: it rejects a prompt, so the brief never reaches it. A model value of `default` means leaving that flag out. A different vendor is preferred, not required. The isolation rules below hold for every one of them.
- A reviewer that exits non-zero, reports a usage limit, or returns nothing has not reviewed. Do not retry it or wait for it. Move to the next, and name in the description the reviewer that ran and why each earlier one did not. A review bot on the pull request that has not finished is not the review.
- Its whole input is `$BRIEF`, written fresh for each review: the base and head commits, the acceptance criteria verbatim, and the reporting rule in the next bullet. Withhold the conversation, the pull request description, the author's summary, test results, and earlier findings, and tell it not to read the pull request or the commit log. Say nothing about what the change fixes or why it is safe.
- It reports only defects it can show, most severe first, ten at most: file and line, the input or state that fails, and the wrong result. An empty report is a valid result. It does not rerun checks CI ran, and opens files outside the diff only to confirm a suspected defect.
- Send its output to a file and read only the findings. Answer each with a commit, or with a command and its output showing the failure cannot occur. An opinion does not dismiss a finding. When neither settles it, or a finding returns after an answer, follow `references/mediator.md`. After a fix, start a new reviewer on the range since the reviewed head with the same criteria; do not resume the earlier one.
- A review covers a patch, not a commit. When the head changes without a fix, as after a rebase, the review stands only if `git diff <base>...<head> | git patch-id --stable` is unchanged and CI is green on the new head.

## Acceptance Tests

- Write them in the Spec state from the requirement, before the implementation exists, and confirm they fail.
- The implementing session does not edit, skip, or weaken them. If one is wrong, send the item back to Spec.
- Where the repository allows it, enforce this in CI: fail a pull request that changes an acceptance test path unless it carries `spec-change`.
- Every bug fix adds a regression that fails on the base and passes on the head.

## Decisions

Decide reversible questions yourself, record the choice and its reason in the pull request, and continue. Stop that item, and do not merge, when it involves any of these:

- Loss or migration of production data, or anything that cannot be undone. Change production data only through a script in the pull request, run dry first, never by an ad hoc query.
- Authentication, authorization, secrets, or a trust boundary.
- Payments or orders, spending money, deploy scripts, deploying, releasing, or publishing.
- Agent instructions, permission settings, CI gates, or check allowlists.
- A requirement that contradicts another requirement or the user's stated intent.

These are the pull requests the user reads before merge; for the rest, the command in the description is the user's check. A question tool such as `AskUserQuestion` halts the session until the user answers: background workers may finish, but their completion notices queue unread. So do not ask while any other item, worker, or check can still advance. Record on the item the decision, the options, and what each option costs, mark it `needs-human`, and continue. Once nothing else can advance, ask every recorded decision in one batch; when the user said they are away, such as "going to bed" or "don't stop", or no question tool is available, put the batch in the final report instead and end.

## Evidence

- Write the pull request description per `references/pr-description.md`. The user reads the spec change, not the code; a correction arrives as a comment on a spec line or acceptance criterion and sends the item back to Spec.
- After the merge, check the change once where it is deployed and record the result on the item before marking it done. If it is not deployed yet, leave the item open.
- Report each check, every criterion's command run on the head included, as `PASS(scope, evidence)`, `FAIL(reason)`, `NOT_RUN(reason)`, or `NOT_APPLICABLE(reason)`. Agreement among agents is not evidence.
