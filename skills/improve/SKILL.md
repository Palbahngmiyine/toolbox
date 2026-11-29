---
name: improve
description: Improve the dolpa line itself from merged pull requests, turning repeated findings into checks and dropping what nothing triggered. Invoke with /dolpa:improve after about ten merged items.
disable-model-invocation: true
---

# Improve

Use this for `/dolpa:improve` after about ten merged items, never during an item. It changes the dolpa skills through a branch in the plugin's source repository: a checkout where, from its top level per `git rev-parse --show-toplevel`, `jq -e '.plugins[] | select(.name == "dolpa" and .source == "./")' .claude-plugin/marketplace.json >/dev/null && test -f skills/deliver/SKILL.md` succeeds. A marketplace that only lists dolpa from another source fails it. Never edit the product repository or the plugin cache for it. Without such a checkout, write the proposed changes in chat for the user. Repository instructions and the user's standing approvals outrank this skill, and the user merges every change it proposes.

- Collect from merged pull requests: review findings, fix cycles per item, and every `needs-human` cause.
- Turn a finding seen twice into a deterministic check such as a lint rule, test, CI step, or hook. Then delete the instruction text it replaces.
- Turn a question asked twice into a recorded decision in the repository's instructions or spec.
- Remove instructions, skills, and plugins that nothing triggered. Compare `/usage` and `/context` before and after, and keep a change only if usage drops without more rework.
- From the competitions, compare how often they converged, which vendor's shape won or was grafted, and fix cycles after Spec. When competitions mostly converge, or a seat neither wins nor is grafted, propose dropping that seat or narrowing the trigger.
- Change an instruction, setting, or gate only with evidence that the same failure happened at least twice, in its own draft pull request for the user to merge, not on the day it was opened.
