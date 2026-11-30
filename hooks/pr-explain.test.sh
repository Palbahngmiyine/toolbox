#!/usr/bin/env bash
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
hook="$here/pr-explain.sh"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/pr-explain.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
failures=0

check() {
  if [[ "$2" == "$3" ]]; then
    echo "ok   $1"
  else
    echo "FAIL $1: expected [$3], got [$2]"
    failures=$((failures + 1))
  fi
}

payload() { jq -n --arg c "$1" --arg d "$tmp" '{tool_name: "Bash", cwd: $d, tool_input: {command: $c}}'; }
verdict() { payload "$1" | "$hook" | jq -r '.hookSpecificOutput.permissionDecision // "passed"'; }
reason() { payload "$1" | "$hook" | jq -r '.hookSpecificOutput.permissionDecisionReason // ""'; }

fence='```'
diagram="${fence}mermaid"$'\nflowchart LR\n  a --> b\n'"${fence}"
compare='(`diff -r base/_site head/_site`)'
decl="Rendered output: unchanged $compare"
ui="Rendered output: changed $compare"
table=$'| | Before | After |\n|---|---|---|\n| result | blocked | passes |'
rows="$decl"$'\n\n'"$table"
uirows="$ui"$'\n\n'"$table"
sides=$'## Before and after\n\n'"$rows"$'\n\n![Before and after](./before-after.png)'
how=$'## How it works\n\nA request passes the guard, then the store.'
edges=$'## Edge cases\n\n> [!WARNING]\n> A session that is already running keeps the old guard.\n\n**Restart is needed**\n- When: the agent started before the merge.'
unverified=$'## Not verified\n\nNone'
notes="$edges"$'\n\n'"$unverified"
printf '%s\n\n%s\n\n%s\n' "$sides" "$how" "$notes" >"$tmp/full.md"
printf '%s\n\n%s\n' \
  $'## 변경 전후\n\n렌더링 결과: 변경 (`diff -r base/_site head/_site`)\n\n| 항목<br>Item | 변경 전<br>Before | 변경 후<br>After |\n|---|---|---|\n| 화면 | ![전](before.png) | ![후](after.png) |' \
  $'## 동작 원리\n\n요청은 검사를 거쳐 저장소로 갑니다.\n\n## 엣지 케이스\n\n없음\n\n## 확인하지 못한 것\n\n없음' >"$tmp/korean.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' $'## Before and after\n\nThe recordings follow, before first.' "$uirows" "$how" "$notes" >"$tmp/recording.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' $'## Before and after\n\nhttps://github.com/user-attachments/assets/0a1b2c' "$rows" "$how" "$notes" >"$tmp/video.md"
printf '%s\n\n%s\n\n%s\n\n%s\n\n%s\n' $'## Before and after\n\nSee the diagram.' "$rows" "$diagram" "$how" "$notes" >"$tmp/mermaid-only.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' $'## Before and after\n\nPass the image with --attach later.' "$rows" "$how" "$notes" >"$tmp/mention.md"
printf '%s\n\n%s\n\n%s\n' $'## Before and after\n\n'"$decl"$'\n\n![Before and after](./before-after.png)' "$how" "$notes" >"$tmp/no-table.md"
printf '%s\n\n%s\n\n%s\n' $'## Before and after\n\n'"$decl"$'\n\n| | After |\n|---|---|\n| result | passes |\n\n![after](./after.png)' "$how" "$notes" >"$tmp/after-only.md"
printf '%s\n\n%s\n\n%s\n' $'## Before and after\n\n'"$decl"$'\n\n| | Before |\n|---|---|\n| result | blocked |\n\n![before](./before.png)' "$how" "$notes" >"$tmp/before-only.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$rows" '![after](after.png)' "$how" "$notes" >"$tmp/no-sides.md"
printf '%s\n\n%s\n' "$sides" "$notes" >"$tmp/no-heading.md"
printf '%s\n\n%s\n\n%s\n' "$sides" "$how" "$unverified" >"$tmp/no-edges.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$sides" "$how" $'## Edge cases\n\n- Restart the agent after the merge.' "$unverified" >"$tmp/no-alert.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$sides" "$how" $'## Edge cases\n\n> [!CAUTION]\n> Rows deleted by the script do not come back.' "$unverified" >"$tmp/caution.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$sides" "$how" $'## Edge cases\n\nNone' "$unverified" >"$tmp/no-cases.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$sides" "$how" $'## Edge cases\n\n> [!NOTE]\n> None of this matters.' "$unverified" >"$tmp/note.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$sides" "$how" $'> [!WARNING]\n> A session that is already running keeps the old guard.' "$unverified" >"$tmp/alert-only.md"
printf '%s\n\n%s\n\n%s\n' "$sides" "$how" "$edges" >"$tmp/no-unverified.md"
printf '%s\n' 'Fixes the bug.' >"$tmp/bare.md"
# Rendered output that changed. The combined image is the case where a changed
# sidebar shipped with only a drawn diagram.
uisides=$'## Before and after\n\n'"$uirows"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$uisides" '![Before and after](./before-after.png)' "$how" "$notes" >"$tmp/ui-combined.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$uisides" $'| Before | After |\n|---|---|\n| ![before](./before.png) | ![after](./after.png) |' "$how" "$notes" >"$tmp/ui-captures.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$uisides" $'<img alt="Before" src="./sidebar-1.png"> <img alt="After" src="./sidebar-2.png">' "$how" "$notes" >"$tmp/ui-img.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$uisides" $'![before](./before.png)\n\n![diagram](./flow.png)' "$how" "$notes" >"$tmp/ui-before-only.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$uisides" 'NOT_RUN(no browser on this machine)' "$how" "$notes" >"$tmp/ui-not-run.md"
printf '%s\n\n%s\n\n%s\n\n%s\n' "$uisides" "$how" "$edges" $'## Not verified\n\nNOT_RUN(no browser on this machine)' >"$tmp/ui-not-run-elsewhere.md"
printf '%s\n\n%s\n\n%s\n' $'## Before and after\n\n'"$table"$'\n\n![Before and after](./before-after.png)' "$how" "$notes" >"$tmp/no-declaration.md"
drawn=$'\n\n'"$table"$'\n\n![Before and after](./before-after.png)'
printf '%s\n\n%s\n\n%s\n' \
  $'## Before and after\n\nRendered output: none\n\nOther repositories write `Rendered output: changed` here.'"$drawn" \
  "$how" "$notes" >"$tmp/quoted.md"
printf '%s\n\n%s\n\n%s\n' $'## Before and after\n\nRendered output: unchanged'"$drawn" "$how" "$notes" >"$tmp/no-command.md"
printf '%s\n\n%s\n\n%s\n' $'## Before and after'"$drawn" \
  $'## How it works\n\nRendered output: unchanged (`diff -r a b`)' "$notes" >"$tmp/declared-elsewhere.md"
printf '%s\n\n%s\n\n%s\n' $'## Before and after\n\n- **Rendered output:** unchanged (`diff -r a b`)'"$drawn" "$how" "$notes" >"$tmp/list-item.md"
cp "$tmp/full.md" "$tmp/with space.md"

for passthrough in 'git status' 'gh pr list' 'gh pr view 3' 'echo gh pr created' 'gh pr create --web' \
  'gh pr create --body-file missing.md' 'gh pr create -F -' 'gh pr edit 3 --body x' \
  'gh pr create --help' 'gh pr create -h' 'gh pr create --dry-run' 'echo gh pr create --fill' \
  'git commit -m "use gh pr create here"' 'grep -n "gh pr create" README.md'; do
  check "passes through: $passthrough" "$(payload "$passthrough" | "$hook")" '{}'
done
check 'passes through malformed input' "$(echo 'not json' | "$hook")" '{}'
check 'passes through when switched off' "$(payload 'gh pr create --fill' | PR_EXPLAIN=0 "$hook")" '{}'

check 'allows a body file with the table, the picture, and every section' "$(verdict 'gh pr create --body-file full.md')" passed
check 'allows Korean headings and a table with two-language cells' "$(verdict 'gh pr create -F korean.md')" passed
check 'allows recordings passed with --attach' \
  "$(verdict 'gh pr create -F recording.md --attach before.mp4 --attach after.mp4')" passed
check 'allows an uploaded video address in the body' "$(verdict 'gh pr create -F video.md')" passed
check 'allows --body-file=path' "$(verdict 'gh pr create --title t --body-file=full.md')" passed
check 'allows a quoted path with a space' "$(verdict 'gh pr create --body-file "with space.md"')" passed
check 'allows an absolute path' "$(verdict "gh pr create --body-file $tmp/full.md")" passed
check 'allows an inline body that opens with a heading' "$(verdict "gh pr create --body \"$(cat "$tmp/full.md")\"")" passed
check 'allows a create after another command' "$(verdict 'git push -u origin x && gh pr create -F full.md')" passed

check 'denies a body with nothing' "$(verdict 'gh pr create --body-file bare.md')" deny
check 'denies --fill' "$(verdict 'gh pr create --fill')" deny
check 'denies a mermaid block as the only picture' "$(verdict 'gh pr create --body-file mermaid-only.md')" deny
check 'denies recordings that are not attached' "$(verdict 'gh pr create -F recording.md')" deny
check 'denies a body file that only mentions --attach' "$(verdict 'gh pr create -F mention.md')" deny
check 'denies a body without the comparison table' "$(verdict 'gh pr create --body-file no-table.md')" deny
check 'denies a table with only an after column' "$(verdict 'gh pr create --body-file after-only.md')" deny
check 'denies a table with only a before column' "$(verdict 'gh pr create --body-file before-only.md')" deny
check 'denies a body without the before and after section' "$(verdict 'gh pr create --body-file no-sides.md')" deny
check 'denies a body without the how it works section' "$(verdict 'gh pr create --body-file no-heading.md')" deny
check 'allows a caution alert' "$(verdict 'gh pr create --body-file caution.md')" passed
check 'allows an edge cases section that says None' "$(verdict 'gh pr create --body-file no-cases.md')" passed
check 'denies a body without the edge cases section' "$(verdict 'gh pr create --body-file no-edges.md')" deny
check 'denies an alert without the edge cases section' "$(verdict 'gh pr create --body-file alert-only.md')" deny
check 'denies edge cases without an alert' "$(verdict 'gh pr create --body-file no-alert.md')" deny
check 'denies a note alert as the warning' "$(verdict 'gh pr create --body-file note.md')" deny
check 'denies a body without the not verified section' "$(verdict 'gh pr create --body-file no-unverified.md')" deny
check 'denies a create after an assignment' "$(verdict 'GH_REPO=o/r gh pr create --fill')" deny
check 'denies a create on a later line' "$(verdict $'git push\ngh pr create --fill')" deny
check 'denies a create in a subshell' "$(verdict '(gh pr create --fill)')" deny
check 'denies --dry-run that carries a description' "$(verdict 'gh pr create --dry-run --body-file bare.md')" deny
check 'denies a description that only mentions --help' "$(verdict 'gh pr create --body "see --help for flags"')" deny
check 'denies a heading that is not at a line start' \
  "$(verdict "gh pr create --body \"${sides} see ## How it works\"")" deny

check 'names only the missing picture' \
  "$(reason 'gh pr create --body-file mermaid-only.md' | grep -c 'is missing a picture of the change.*--attach\. Write')" 1
check 'names only the missing table' \
  "$(reason 'gh pr create --body-file no-table.md' | grep -c 'is missing a table with a before column and an after column\. Write')" 1
check 'names the missing before and after section and the rendered output line it holds' \
  "$(reason 'gh pr create --body-file no-sides.md' |
    grep -c "is missing a '## Before and after' section and a 'Rendered output: [^.]*\. Write")" 1
check 'names only the missing how it works section' \
  "$(reason 'gh pr create --body-file no-heading.md' | grep -c "is missing a '## How it works' section")" 1
check 'names only the missing edge cases section' \
  "$(reason 'gh pr create --body-file no-edges.md' | grep -c "is missing a '## Edge cases' section that opens with a > \[!WARNING\] or > \[!CAUTION\] alert, or says None\. Write")" 1
check 'names only the missing not verified section' \
  "$(reason 'gh pr create --body-file no-unverified.md' | grep -c "is missing a '## Not verified' section\. Write")" 1
check 'names only the missing rendered output line' \
  "$(reason 'gh pr create --body-file no-declaration.md' | grep -c "is missing a 'Rendered output: changed', 'unchanged', or 'none' line in that section, with the command that compared base and head in backticks unless none\. Write")" 1
check 'names only the missing captures' \
  "$(reason 'gh pr create --body-file ui-combined.md' | grep -c 'is missing real captures of the changed screen.*NOT_RUN(reason) under the heading\. Write')" 1
check 'names all seven when all are missing' \
  "$(reason 'gh pr create --body-file bare.md' |
    grep -c 'Before and after.* and a table.* and a .Rendered output.* and a picture.* and a .## How it works.* and a .## Edge cases.* and a .## Not verified')" 1

check 'allows separate before and after captures when the rendered output changed' \
  "$(verdict 'gh pr create -F ui-captures.md')" passed
check 'allows img tags whose alt texts say before and after' "$(verdict 'gh pr create -F ui-img.md')" passed
check 'allows a draft with NOT_RUN under the heading in place of the captures' \
  "$(verdict 'gh pr create --draft -F ui-not-run.md')" passed
check 'allows -d as the draft flag' "$(verdict 'gh pr create -d -F ui-not-run.md')" passed
check 'denies one combined image when the rendered output changed' "$(verdict 'gh pr create -F ui-combined.md')" deny
check 'denies a drawn image beside a before capture only' "$(verdict 'gh pr create -F ui-before-only.md')" deny
check 'denies one combined recording when the rendered output changed' \
  "$(verdict 'gh pr create -F recording.md --attach before-after.mp4')" deny
check 'denies NOT_RUN in place of the captures when not a draft' "$(verdict 'gh pr create -F ui-not-run.md')" deny
check 'denies a draft whose NOT_RUN is outside the before and after section' \
  "$(verdict 'gh pr create --draft -F ui-not-run-elsewhere.md')" deny
check 'denies a body without the rendered output line' "$(verdict 'gh pr create -F no-declaration.md')" deny
check 'ignores a rendered output value quoted in prose' "$(verdict 'gh pr create -F quoted.md')" passed
check 'denies unchanged without the comparing command' "$(verdict 'gh pr create -F no-command.md')" deny
check 'denies a rendered output line outside the before and after section' \
  "$(verdict 'gh pr create -F declared-elsewhere.md')" deny
check 'allows the rendered output line as a bold list item' "$(verdict 'gh pr create -F list-item.md')" passed
sed 's/^Rendered output: changed/**Rendered output:** changed/' "$tmp/ui-combined.md" >"$tmp/ui-bold.md"
check 'reads a bold rendered output line as changed' \
  "$(reason 'gh pr create -F ui-bold.md' | grep -c 'missing real captures')" 1

if [[ "$failures" -gt 0 ]]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
