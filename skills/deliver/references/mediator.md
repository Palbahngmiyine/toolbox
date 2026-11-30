# Mediator

Read this when the line's Review reaches a finding that the author and the reviewer cannot settle. Repository instructions and the user's standing approvals outrank this file. This file is read, not invoked, so each `${user_config.KEY}` here takes the value `SKILL.md` gives.

## When

Send one finding to the mediator when any of these holds:

- The author disputes it, and no command output shows that the failure cannot occur.
- A later review round reports a finding the author already answered: the same file and the same failure.
- The fix-cycle cap is reached with the finding still open. The cap stands: the verdict goes into the `needs-human` report, and the user decides.

A finding a commit or a command output can settle never goes to the mediator.

## Who

The mediator is in `${user_config.allowed_vendors}` and is neither the author's vendor nor that finding's reviewer's. Try `agy` first. When the reviewer was the Gemini CLI, Google is already taken, so use another allowed vendor. With no vendor left, mark the finding `needs-human`.

## Run

- One fresh read-only process per finding. Its whole input is the finding verbatim, the author's answer verbatim, the base and head commits, and the acceptance criteria. Withhold the conversation, the pull request description, and other verdicts.
- Ask for JSON through `--json-schema` with three required strings: `verdict`, one of `defect`, `not_defect`, or `cannot_tell`; `citation`, a `file:line`; and `reason`, one sentence.
- With `agy`, put every flag before `-p`; a flag after the prompt is ignored. Plan mode blocks writes, and reading needs prefix allow rules, since a headless run denies every unlisted command. A chained command such as `git rev-parse HEAD && git show <head>` fails the prefix check as a whole, and the first denial ends the run with exit 0 and an empty `.response`, so end the brief with: run one shell command per call, never chained with `&&`, `;`, or `|`, and only `cat`, `sed -n`, `grep`, `ls`, `git diff`, or `git show`. An empty `.response` is a run that fails. A model value of `default` means leaving `--model` out:

  ```
  OUT=$(mktemp -d "${TMPDIR:-/tmp}/dolpa.XXXXXX")
  agy --mode plan --model ${user_config.agy_model} \
    --settings '{"permissions":{"allow":["command(cat)","command(sed -n)","command(grep)","command(ls)","command(git diff)","command(git show)"]}}' \
    --output-format json --json-schema "$SCHEMA" -p "$BRIEF" > "$OUT/mediator.json"
  jq -r '.response | fromjson | "\(.verdict) \(.citation) \(.reason)"' "$OUT/mediator.json"
  ```

- Another vendor runs its command from the line's Review with this brief, under the same read-only or throwaway-worktree condition, writing to `"$OUT"`, never into the repository.

## Verdict

- `defect`: fix it. The fix counts toward the line's three fix cycles.
- `not_defect`: open the citation yourself. When it shows what the reason says, dismiss the finding and record the verdict and citation in the pull request.
- `cannot_tell`, a citation that does not show what the reason says, or a run that fails: mark the finding `needs-human`.
- The verdict is final for that finding. Do not argue it again or send it to a second mediator. Agreement between the mediator and either side is not evidence; the cited line is.

Report each mediated finding in the pull request in one line: the finding, the reviewer, the mediator, the verdict, and the citation.
