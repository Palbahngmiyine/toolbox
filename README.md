# Palbahngmiyine's Toolbox

LLM과 함께 일할 때 필요한 도구를 모아 두는 곳입니다. 에이전트가 읽고 따르는 지침인 스킬과, 프롬프트를 보내거나 에이전트가 도구를 쓰기 직전에 자동으로 실행되는 스크립트인 훅이 들어 있습니다.

| 경로 | 용도 |
|---|---|
| `dolpa` 플러그인 | 작업 하나를 스펙부터 병합된 PR까지 적은 토큰으로 진행합니다. 작업은 스펙의 태스크, 이슈, 대화로 받은 요청 중 무엇이든 됩니다. 결정적 검사를 먼저 거치고 독립 리뷰는 한 번만 받습니다. 명령은 `/dolpa:deliver`(작업 하나), `/dolpa:parallel`(큰 작업의 병렬 진행), `/dolpa:criteria`(사람과 함께 정하는 정량적 완료 기준), `/dolpa:design`(코드 전 설계), `/dolpa:compete`(세 벤더 후보 경쟁), `/dolpa:teach`(변경 설명과 퀴즈), `/dolpa:research`(목표가 기다리는 질문만 1차 자료로 답함, 단독 사용 가능), `/dolpa:improve`(라인 자체 개선)입니다. 스킬 파일은 `skills/` 아래 같은 이름의 폴더에 있습니다. |
| `skills/conventional-commit` | Conventional Commits 형식으로 커밋 메시지를 씁니다. |
| `skills/fork-pr` | fork에서 upstream으로 PR을 엽니다. |
| `skills/evening-socratic-journal` | 그날의 에이전트 세션을 문답을 거쳐 일기로 남깁니다. |
| `hooks/quiet-checks.sh` | 테스트·린트·빌드 출력을 로그 파일로 보내고 에이전트에게는 끝부분만 보여 줍니다. |
| `hooks/secret-guard.sh` | 토큰, 웹훅 주소, 개인 키가 들어 있는 프롬프트·셸 명령·파일 쓰기를 차단합니다. |
| `hooks/pr-explain.sh` | PR 설명에 변경 전후 구역, 전후 비교 표, 렌더링 결과가 바뀌었는지 밝힌 줄, 변경을 보여 주는 이미지나 영상(렌더링 결과가 바뀌었으면 따로 찍은 변경 전·후 화면), 동작 원리 설명, 경고 상자가 있는 엣지 케이스, 확인하지 못한 것이 없으면 `gh pr create`를 차단합니다. |

## 설치

`dolpa`는 플러그인으로 설치합니다. 설치하면 `/dolpa:parallel`처럼 `dolpa:` 뒤에 명령 이름을 붙여 부릅니다.

```bash
claude plugin marketplace add Palbahngmiyine/toolbox
```

```bash
claude plugin install dolpa@toolbox
```

Claude Code 2.1.275 이상에서는 세션 안에서 `/plugin install dolpa --marketplace Palbahngmiyine/toolbox` 한 줄로도 설치합니다. 설치한 플러그인은 복사본이라 저장소를 고쳐도 바로 반영되지 않습니다. `claude plugin marketplace update toolbox` 다음에 `claude plugin update dolpa@toolbox`를 실행합니다. 이미 열려 있는 세션은 예전 스킬을 계속 쓰므로, 그 세션에서 `/reload-plugins`를 실행하거나 새 세션을 시작합니다.

설정값은 세션 안에서 `/plugin configure dolpa@toolbox`나 `/config`로 정합니다. 정하지 않은 값은 아래 기본값을 쓰고, 마켓플레이스를 지웠다가 다시 설치하면 정한 값도 사라지므로 다시 정합니다. 값은 `/dolpa:` 명령을 부를 때만 스킬 본문에 들어갑니다.

| 설정 | 기본값 | 쓰는 곳 |
|---|---|---|
| `allowed_vendors` | `claude,codex,gemini,agy,cursor-agent` | 저장소 코드를 읽어도 되는 CLI입니다. 빠진 벤더는 리뷰, compete, 중재에서 부르지 않습니다. 이 값을 이미 저장했다면 `agy`가 없으니 직접 더합니다. |
| `review_order` | `codex,gemini,cursor-agent` | 독립 리뷰에 다른 벤더 CLI를 시도하는 순서입니다. |
| `claude_model`, `codex_model`, `gemini_model` | `default` | codex와 gemini는 리뷰와 compete에서, claude는 compete 자리에서 넘기는 모델입니다. 작업자 모델은 dolpa의 모델 표를 따릅니다. `default`면 모델 플래그를 빼서 CLI 자체 기본값을 씁니다. |
| `agy_model` | `default` | 작성자와 리뷰어가 합의하지 못한 발견을 agy가 중재할 때 넘기는 모델입니다. |
| `max_budget_usd` | `5` | parallel 작업자와 compete의 `claude -p --max-budget-usd` 값입니다. |

예전에 스킬 디렉터리 링크로 설치했다면, `ls -l ~/.claude/skills`로 두 링크가 이 저장소를 가리키는지 확인한 뒤 지웁니다. 남겨 두면 `/dolpa`(링크된 작업 트리)와 `/dolpa:deliver`(플러그인 복사본)가 함께 보이고 내용이 서로 달라집니다.

```bash
rm ~/.claude/skills/dolpa ~/.claude/skills/dolpa-swarm
```

나머지 스킬은 에이전트의 스킬 디렉터리에 링크합니다.

```bash
ln -s "$PWD/skills/fork-pr" ~/.claude/skills/fork-pr
```

훅은 `~/.claude/settings.json`에 등록합니다. 경로는 이 저장소를 받은 위치로 바꿉니다.

```json
{
  "hooks": {
    "UserPromptSubmit": [
      { "hooks": [{ "type": "command", "command": "/path/to/toolbox/hooks/secret-guard.sh" }] }
    ],
    "PreToolUse": [
      { "matcher": "Bash", "hooks": [{ "type": "command", "command": "/path/to/toolbox/hooks/quiet-checks.sh" }] },
      { "matcher": "Bash|Write|Edit", "hooks": [{ "type": "command", "command": "/path/to/toolbox/hooks/secret-guard.sh" }] },
      { "matcher": "Bash", "hooks": [{ "type": "command", "command": "/path/to/toolbox/hooks/pr-explain.sh" }] }
    ]
  }
}
```

## 훅 설정

`quiet-checks.sh`는 인식한 검사 명령이 성공하면 마지막 5줄, 실패하면 마지막 80줄을 보여 주고 종료 상태와 로그 경로를 덧붙입니다. 줄 수는 `QUIET_CHECKS_OK_LINES`와 `QUIET_CHECKS_FAIL_LINES`로 바꿉니다. 명령 앞에 `QUIET_CHECKS=0`을 붙이면 그 명령은 손대지 않고 실행합니다.

`secret-guard.sh`는 임의의 문자열이 아니라 알려진 자격 증명 접두사만 검사합니다. 차단된 프롬프트는 모델로 전송되지 않지만 로컬 프롬프트 기록에는 남을 수 있으므로, 실제 값이었다면 교체해야 합니다. 끄려면 에이전트를 `SECRET_GUARD=0`으로 시작합니다.

`pr-explain.sh`는 `gh pr create`의 설명에서 일곱 가지를 찾습니다. 첫째는 줄 첫머리의 `## Before and after` 또는 `## 변경 전후` 제목입니다. 둘째는 전후 비교 표로, `Before`(또는 `변경 전`) 칸과 `After`(또는 `변경 후`) 칸이 나란히 있는 표의 행입니다. 셋째는 base와 head의 렌더링 결과를 비교한 결과를 밝힌 줄입니다. 변경 전후 구역 안에 줄 하나로 `Rendered output: changed`·`unchanged`·`none` 또는 `렌더링 결과: 변경`·`동일`·`없음`을 쓰고, `none`·`없음`이 아니면 같은 줄에 비교한 명령을 백틱으로 감싸 붙입니다. 넷째는 변경을 보여 주는 자료로, 본문의 이미지나 영상 또는 `--attach`로 올리는 파일입니다. `mermaid` 코드 블록만으로는 통과하지 않습니다. 렌더링 결과가 바뀌었다면(`changed`·`변경`) UI 변경으로 보고, 이름이나 대체 텍스트에 `before`(또는 `변경 전`)가 들어간 자료와 `after`(또는 `변경 후`)가 들어간 자료가 따로 있어야 합니다. `before-after.png`처럼 두 말이 함께 든 이미지 하나는 인정하지 않습니다. 화면을 실행할 수 없을 때는 `--draft`로 열고 변경 전후 구역에 `NOT_RUN(사유)`를 쓰면 통과합니다. 다섯째는 줄 첫머리의 `## How it works` 또는 `## 동작 원리` 제목입니다. 여섯째는 `## Edge cases` 또는 `## 엣지 케이스` 제목과 GitHub 경고 상자(`> [!WARNING]` 또는 `> [!CAUTION]`)이며, 경고할 사례가 없으면 제목 바로 아래에 `None`이나 `없음`이라고 씁니다. 일곱째는 `## Not verified` 또는 `## 확인하지 못한 것` 제목입니다. 명령에 직접 쓴 본문이 제목으로 시작하면 여는 따옴표 바로 뒤의 제목도 인정합니다. 설명은 명령에 직접 쓴 본문이나 `--body-file`로 넘긴 파일에서 읽습니다. `gh`가 명령 자리에 있을 때만 검사하므로, 커밋 메시지나 `echo` 안에 그 문구가 들어 있는 것은 막지 않습니다. `--web`으로 여는 PR, `gh pr edit`, 설명이 없는 `--help`와 `--dry-run`도 검사하지 않습니다. 끄려면 에이전트를 `PR_EXPLAIN=0`으로 시작합니다.
