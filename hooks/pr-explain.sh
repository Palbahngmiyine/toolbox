#!/usr/bin/env bash
# PreToolUse hook for the Bash tool. Denies `gh pr create` when the pull request
# description lacks a before and after section, a table that compares the two
# states, a line that says whether the rendered output changed, a picture of
# the change (separate before and after captures when it changed), a section
# that explains how it works, an edge cases section with an alert, or a not
# verified section.
# It reads the description from the command or from its body file. Anything
# else passes through.
set -euo pipefail

input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input" 2>/dev/null) || cmd=""
cwd=$(jq -r '.cwd // empty' <<<"$input" 2>/dev/null) || cwd=""

# `gh` must stand where a command starts: at the beginning, or after a separator,
# with optional NAME=value assignments before it. The words inside a commit
# message or an echo are not a command.
start='(^|[;&|('$'\n''])[[:space:]]*([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*'
create="${start}gh[[:space:]]+pr[[:space:]]+create([[:space:]]|\$)"
web='[[:space:]](--web|-w)([[:space:]]|$)'
# --help and --dry-run create nothing. They pass only when the command carries
# no description, so a description that mentions them is still checked.
info='[[:space:]](--help|-h|--dry-run)([[:space:]]|$)'
body='[[:space:]](--body|-b|--body-file|-F|--fill[a-z-]*|--template|-T)([[:space:]=]|$)'
if [[ "${PR_EXPLAIN:-1}" == 0 || ! "$cmd" =~ $create || "$cmd" =~ $web ]] ||
  [[ "$cmd" =~ $info && ! "$cmd" =~ $body ]]; then
  echo '{}'
  exit 0
fi

text=$cmd
file='[[:space:]](--body-file|-F)[[:space:]=]+("[^"]+"|'"'[^']+'"'|[^[:space:]]+)'
if [[ "$cmd" =~ $file ]]; then
  path=${BASH_REMATCH[2]}
  path=${path#[\"\']}
  path=${path%[\"\']}
  [[ "$path" == /* || -z "$cwd" ]] || path="$cwd/$path"
  if [[ ! -f "$path" || ! -r "$path" ]]; then
    echo '{}'
    exit 0
  fi
  text=$(cat "$path")
fi

# A heading starts a line, or opens an inline body right after its quote.
line=$'(^|\n|["\'])'
sides="${line}#{2,3}[[:space:]]+(Before and after|변경 전후)"
heading="${line}#{2,3}[[:space:]]+(How it works|동작 원리)"
edges="${line}#{2,3}[[:space:]]+(Edge cases|엣지 케이스)"
# The section warns in a GitHub alert, or says that there is nothing to warn of.
alert=$'(^|\n)>[[:space:]]*\\[!(WARNING|CAUTION)\\]'
none="${edges}[^"$'\n'"]*"$'\n+'"(None|없음)"
unverified="${line}#{2,3}[[:space:]]+(Not verified|확인하지 못한 것)"
# A table row whose neighboring cells name the two states.
table=$'\\|[^|\n]*([Bb]efore|변경 전)[^|\n]*\\|[^|\n]*([Aa]fter|변경 후)[^|\n]*\\|'
# What can show a change: an image in the description, a video in it, or a file
# uploaded with --attach. A mermaid block is none of these.
image='!\[[^]]*\]\(|<img[[:space:]]'
video='<video[[:space:]]|https://github\.com/user-attachments/assets/'
attach='[[:space:]]--attach[[:space:]=]+[^[:space:]]'

# The result of comparing what base and head render, on its own line in the
# before and after section. `changed` is a UI change. `changed` and `unchanged`
# name the comparing command in backticks on the same line; `none` needs none.
rendered=$'(^|\n)[[:space:]]*([-*][[:space:]]+)?\\**(Rendered output|렌더링 결과)\\**:\\**[[:space:]]*'
declared="${rendered}"'((changed|unchanged|변경|동일)[^`'$'\n'']*`[^`'$'\n'']+`|none|없음)'
changed="${rendered}(changed|변경)"
# A reference that can carry a before or after label: an image, an img tag, or
# an attached file.
ref='!\[[^]]*\]\([^)]*\)|<img[[:space:]][^>]*>'
attached='[[:space:]]--attach[[:space:]=]+("[^"]+"|'"'[^']+'"'|[^[:space:]]+)'
draft='[[:space:]](--draft|-d)([[:space:]]|$)'

# Succeeds when the description shows the change before and after.
shows_change() {
  [[ "$text" =~ $image || "$text" =~ $video || "$cmd" =~ $attach ]]
}

# Prints `before`, `after`, or nothing for one reference. A reference that
# names both, such as before-after.png, is neither.
label() {
  local s=$1 b=0 a=0
  [[ "$s" == *[Bb][Ee][Ff][Oo][Rr][Ee]* || "$s" == *"변경 전"* ]] && b=1
  [[ "$s" == *[Aa][Ff][Tt][Ee][Rr]* || "$s" == *"변경 후"* ]] && a=1
  if [[ $b == 1 && $a == 0 ]]; then
    echo before
  elif [[ $a == 1 && $b == 0 ]]; then
    echo after
  fi
}

# Succeeds when one reference is labeled before and another after.
has_captures() {
  local source rest seen="" r
  for source in "$text" "$cmd"; do
    rest=$source
    while [[ "$rest" =~ $ref || ("$source" == "$cmd" && "$rest" =~ $attached) ]]; do
      r=${BASH_REMATCH[0]}
      rest=${rest#*"$r"}
      seen+=" $(label "$r")"
    done
  done
  [[ "$seen" == *before* && "$seen" == *after* ]]
}

# The text of the before and after section, up to the next level-two heading.
section=""
if [[ "$text" =~ $sides ]]; then
  section=${text#*"${BASH_REMATCH[0]}"}
  nl=$'\n'
  section=${section%%"$nl## "*}
fi

missing=()
[[ "$text" =~ $sides ]] ||
  missing+=("a '## Before and after' section")
[[ "$text" =~ $table ]] ||
  missing+=("a table with a before column and an after column")
[[ "$section" =~ $declared ]] ||
  missing+=("a 'Rendered output: changed', 'unchanged', or 'none' line in that section, with the command that compared base and head in backticks unless none")
if [[ "$section" =~ $changed ]]; then
  has_captures || [[ "$cmd" =~ $draft && "$section" == *"NOT_RUN("* ]] ||
    missing+=("real captures of the changed screen: one image or recording labeled before and another labeled after, or a draft with NOT_RUN(reason) under the heading")
else
  shows_change ||
    missing+=("a picture of the change: a drawn before and after image, passed with --attach")
fi
[[ "$text" =~ $heading ]] ||
  missing+=("a '## How it works' section that explains the principle")
[[ "$text" =~ $edges && ("$text" =~ $alert || "$text" =~ $none) ]] ||
  missing+=("a '## Edge cases' section that opens with a > [!WARNING] or > [!CAUTION] alert, or says None")
[[ "$text" =~ $unverified ]] ||
  missing+=("a '## Not verified' section")

if [[ ${#missing[@]} -eq 0 ]]; then
  echo '{}'
  exit 0
fi

reason="pr-explain: the pull request description is missing"
for i in "${!missing[@]}"; do
  [[ "$i" -eq 0 ]] || reason+=" and"
  reason+=" ${missing[$i]}"
done
reason+=". Write the description to a file and pass it with --body-file."
jq -n --arg reason "$reason" '{hookSpecificOutput: {hookEventName: "PreToolUse",
  permissionDecision: "deny", permissionDecisionReason: $reason}}'
