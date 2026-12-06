# SETUP — 새 PC에서 오케스트레이션 환경 만들기

이 파일은 **Claude Code가 읽고 실행하는 셋업 진입점**입니다.

## 사람이 할 일 (1분)

준비물: Claude Code, git, Node.js LTS (oh-my-claudecode의 hooks와 HUD가 Node로 동작합니다)

```bash
git clone git@github.com:sitdownSeungpyo/miles-dev-skills.git ~/miles-dev-skills
cd ~/miles-dev-skills
claude
```

그리고 Claude Code에게:

> SETUP.md 읽고 셋업해줘

## Claude가 할 일

`skills/orchestration-setup/SKILL.md`를 읽고 그 절차를 0단계부터 순서대로 실행하세요. 요약:

1. Preflight: Claude Code, git, node 버전과 OS 확인
2. 이 저장소를 `$REPO`로 사용 (dirty가 아니면 `git pull --ff-only`)
3. 플러그인 2개 설치 또는 업데이트: `miles-dev-skills@miles-dev-skills`, `oh-my-claudecode@omc`
4. OMC 셋업: CLAUDE.md coordinator(`setup-claude-md.sh global overwrite`), HUD 상태줄, 캐시 복구
   - 3b. companion 플러그인 제안 (그룹별, 수락한 것만 설치·이미 있으면 건너뜀): (a) claude-mem + superpowers, (b) ui-ux-pro-max + anatomy + pixelfx, (c) remotion + marketingskills
5. `~/.claude/settings.json`의 `"model"`을 `"fable"`로 변경 (백업 후 다른 키 보존, 사용자 확인)
6. `~/.claude/CLAUDE.md`의 OMC 블록 뒤에 miles 하드웨어 안전 블록 추가/갱신 (마커로 중복 방지)
7. 검증 결과를 붙여서 보고하고, 새 세션을 열라고 안내

모든 단계는 멱등입니다. 이미 된 단계는 건너뛰고, 그렇다고 보고합니다.

## 업데이트 후

플러그인 업데이트는 `~/.claude/CLAUDE.md`에 이미 들어간 miles 오버레이 블록을 갱신하지 않습니다. 플러그인을 업데이트한 뒤 `skills/orchestration-setup/SKILL.md`의 **5단계 "miles overlay block in `~/.claude/CLAUDE.md`"**(위 요약의 6번)를 다시 실행하세요. 블록이 템플릿과 같으면 "up to date"로 건너뛰고, 설치된 버전이 더 오래됐으면(버전은 X.Y.Z 숫자 단위로 비교) diff를 먼저 보여주고, `~/.claude/CLAUDE.md.bak-YYYYMMDD-HHMMSS` 백업을 새로 만든 직후 블록 전체를 교체하고 이전→새 버전을 보고합니다. 설치된 버전이 더 새롭거나, 같은 버전인데 내용이 다르거나, 버전이 `X.Y.Z` 형식이 아니면(예: `v2.4`, `v2.4.2-local`) 교체하지 않고 diff를 보여준 뒤 묻습니다. 마커가 중복이거나 한쪽만 있거나 역순이면 아무것도 바꾸지 않고 멈춥니다. 블록이 없는데 `<!-- OMC:END -->`도 없으면 추가하지 않고 멈춥니다. CRLF 파일도 줄 끝 `\r`을 떼고 마커를 판별합니다.
