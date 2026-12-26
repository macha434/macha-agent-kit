#!/usr/bin/env bash
# スキル間で同じ内容にする節が、shared/ と一致するかを確かめる。
set -euo pipefail
bash "$(dirname "${BASH_SOURCE[0]}")/sync-shared.sh" --check
