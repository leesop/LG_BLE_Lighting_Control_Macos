#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GITDIR="${LGLIGHT_GITDIR:-$HOME/lglight-mac.git}"

if [[ ! -d "$GITDIR" ]]; then
  echo "bare 저장소가 없습니다: $GITDIR"
  echo "다음으로 초기화할 수 있습니다:"
  echo "  git init --bare \"$GITDIR\""
  echo "  git --git-dir=\"$GITDIR\" --work-tree=\"$ROOT\" add -A && git commit -m 'Initial commit'"
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI(gh)가 필요합니다: brew install gh"
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "먼저 로그인하세요: gh auth login -h github.com"
  exit 1
fi

if ! gh repo view leesop/LG_BLE_Lighting_Control_Macos >/dev/null 2>&1; then
  echo "GitHub에 저장소 생성 중…"
  gh repo create LG_BLE_Lighting_Control_Macos \
    --public \
    --description "macOS menu bar app for legacy LG smart bulbs over BLE"
fi

echo "main 브랜치 푸시 중…"
git --git-dir="$GITDIR" --work-tree="$ROOT" push -u origin main
echo "완료: https://github.com/leesop/LG_BLE_Lighting_Control_Macos"
