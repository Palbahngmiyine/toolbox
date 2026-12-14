---
name: parallel
description: Run work too large for one dolpa item as parallel lanes of items that never touch the same paths, each through the dolpa line, then land them in order. Invoke with /dolpa:parallel. Not for one item or for several answers to one decision.
disable-model-invocation: true
---

# Parallel

Use this for `/dolpa:parallel <work>`: one piece of work too large for one item. Do not use it for a single item or for gathering several answers to one decision; that is `/dolpa:compete`.

Run many items of the work through the line in `${CLAUDE_SKILL_DIR}/../deliver/SKILL.md` at once. Each worker follows the line up to a reviewed, green head; this file decides what runs when and lands the results. Repository instructions and the user's standing approvals outrank both.

Parallel work does not lower what an item costs. It shortens the wait, and every conflict, duplicate, or rebase it causes is paid for twice. Prefer fewer lanes that never collide over more lanes that do.

## Roles

| Role | Does | Reads |
|---|---|---|
| Coordinator | Slices, schedules, starts workers, lands, reports. Writes no product code. Only the coordinator merges a pull request or changes its base. | Item records and `gh` JSON fields. Never a diff or a worker's output. |
| Worker | Takes one item through the line to a reviewed, green head in its own worktree and fresh session, then stops. Writes only its own branch. | Its item, its spec section, and the files the item names. |

## Slice

Do this once, on the strongest model, before any worker starts.

- Write the spec for the whole work, then cut it into items that each pass Intake and the line's size limit. Settle a decision that spans items with `${CLAUDE_SKILL_DIR}/../design/SKILL.md` before cutting.
- Settle every item's criteria with the user per `${CLAUDE_SKILL_DIR}/../criteria/SKILL.md`, in one batch for all items, before any worker starts. A worker has no one to ask, so an item with an open target does not start.
- Record the items where the repository already tracks work, such as the spec's task list or sub-issues. Each item names the paths it may change and the items it depends on. A worker that needs a path outside its list stops and reports; it does not edit that path.
- Give a file that many items must touch, such as registration, routing, schema, or a lock file, to one item scheduled before the others.
- Branch items from the base branch. Stack an item on another only when it needs code that is not merged yet.
- The item list shows every item in one line with its lane and state. It is the only shared memory, so a fresh session can take over as coordinator at any point.

## Lanes

A lane is a chain of items in which each depends on the one before. Items in a lane run one after another; lanes run side by side.

- Two lanes run together only when their path lists do not overlap. Otherwise join them into one lane.
- Width is the number of lanes running at once: the user's number, else three. It replaces the line's in-progress limit for this run. Do not raise it mid-run to catch up.
- Start a lane's next item only after the previous one is merged. Without a standing merge approval, start it after the previous head is reviewed and green, stacked on that head.
- Before starting an item, run the check for existing work in the line's Start Conditions.

## Run

- Run a pilot first: one item alone through the whole line, landed where merging is approved. Correct the item size, the path lists, and the brief from what it shows before starting a second lane.
- A worker is a headless session whose whole brief is `/dolpa:deliver <item> stop at a reviewed, green head; the coordinator merges`, which loads the line with its paths and settings filled in. Do not use a subagent as a worker: it can only read the file, where they stay unreplaced. Do not paste the plan or another item's result into the brief.
- Start workers in the background, for example `claude -p --worktree <item> --permission-mode <mode> --model <m> --max-budget-usd ${user_config.max_budget_usd} "<brief>"`, where `<mode>` is the one the user approved for unattended runs; a worker cannot answer a permission prompt, so with no approved mode ask the user once before starting. One worktree holds one item.
- Wait on completion notices or `gh pr checks <n> --watch`. Do not poll, and do not read a worker's output while it runs.
- A worker ends with at most five lines: item, pull request, state, blocker. Take everything else from `gh pr view <n> --json state,mergeable,statusCheckRollup,labels`.
- After slicing, the coordinator's remaining work is reading JSON and following this list. Run it in a fresh session on a small model.

## Land

- Without a standing merge approval, land nothing. Report the reviewed, green pull requests in the order they should land.
- Land one pull request at a time, in the order items became reviewed and green. Wait for the base branch to be green before the next.
- In a stack, land from the bottom and stop at the first pull request that is not reviewed and green on its current head. A pull request whose base is still its parent's branch merges into that branch, not the base branch.
- After each merge, read back `gh pr view <n> --json state,baseRefName,mergedAt`. Then move the next pull request onto the base branch with `gh pr edit <n> --base <base>` before landing it.
- When a base change or update moves a head, apply the patch rule in the line's Review before trusting the earlier review.
- A worker updates its own branch from the base only when GitHub reports a conflict or when it starts its next item.
- A conflict in a path outside both items' lists means the slicing was wrong. Stop both lanes and correct the path lists before resolving it.
- Remove each item's branch and worktree when it merges.

## Stop

- An item that reaches a decision listed in the line's Decisions, or the fix-cycle cap, is marked `needs-human` with its question recorded on the item. Its lane stops; other lanes continue. The coordinator does not ask while a worker runs or a pull request can still land: it keeps landing and starting the other lanes, and asks per the line's Decisions only when every lane is stopped or done.
- Stop the whole parallel run when the base branch is red, when two items in a row fail for the same cause, or when the budget the user set is spent.
- Do not restart a stopped item in another lane to get around its block.

## Report

End with one table built from `gh` and the item records, not from memory: item, lane, pull request, state, criteria passed out of total, fix cycles. Put `needs-human` items first with the question each one needs answered, then the pull requests the user reads before merge.
