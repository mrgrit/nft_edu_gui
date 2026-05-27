#!/usr/bin/env bash
# nft_edu_gui 배포 스크립트 — 대상 컨테이너에 단일 파일 앱을 복사하고 기동한다.
# 6v6 호스트에서 직접 실행하거나, 원격이면 README 의 ssh 변형을 참고.
#   사용:  ./deploy.sh [CONTAINER] [PORT]
#   기본:  CONTAINER=6v6-fw  PORT=8080
set -euo pipefail
CONTAINER="${1:-6v6-fw}"
PORT="${2:-8080}"
DST="/opt/nft_edu_gui"
SRC="$(cd "$(dirname "$0")" && pwd)"

echo "[deploy] $CONTAINER:$PORT  <-  $SRC"
docker exec "$CONTAINER" mkdir -p "$DST/static"
docker cp "$SRC/server.py"   "$CONTAINER:$DST/server.py"
docker cp "$SRC/static/."    "$CONTAINER:$DST/static/"

# 기존 인스턴스 종료. pkill 을 bash -c 로 감싸면 그 셸의 cmdline 이 패턴과 일치해
# 셸 자신이 죽으므로(self-match) docker exec 가 비정상 종료된다. 직접 실행한다(pkill 은 자기 PID 제외).
docker exec "$CONTAINER" pkill -f "$DST/server.py" 2>/dev/null || true
sleep 1
docker exec -d "$CONTAINER" python3 "$DST/server.py" "$PORT"
sleep 2
echo -n "[deploy] running pid: "
docker exec "$CONTAINER" pgrep -f "$DST/server.py" | head -1 || echo "WARN: 프로세스 미확인"
echo "[deploy] done — http://<host>:$PORT (컨테이너 내부 0.0.0.0:$PORT)"
