#!/usr/bin/env bash
# 웹 체험판(랭킹 없음)을 만들어 docs/play/ 에 넣는다. GitHub Pages 주소:
#   https://justkevin2570-hash.github.io/NODE_SWAP_Game/play/
# 쓰지 않는 렌더러(skwasm 등)와 디버그 심볼은 빼서 용량을 줄인다.
set -euo pipefail
cd "$(dirname "$0")/.."
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run --base-href /NODE_SWAP_Game/play/
rm -rf docs/play && mkdir -p docs/play
cp -r build/web/. docs/play/
rm -f docs/play/.last_build_id docs/play/flutter.js.map
find docs/play/canvaskit -name '*.symbols' -delete
rm -rf docs/play/canvaskit/skwasm* docs/play/canvaskit/wimp* docs/play/canvaskit/webparagraph
du -sh docs/play
