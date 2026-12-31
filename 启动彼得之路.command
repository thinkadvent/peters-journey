#!/bin/zsh
set -eu
cd "${0:A:h}"
for engine in "${GODOT_BIN:-}" "$PWD/.engine/Godot.app/Contents/MacOS/Godot" "/Applications/Godot.app/Contents/MacOS/Godot" "$(command -v godot || true)"; do
    if [[ -x "$engine" && -f "$engine" ]]; then
        if [[ ! -d game/.godot/imported ]]; then
            "$engine" --headless --path game --import
        fi
        exec "$engine" --path game "$@"
    fi
done
echo "请安装 Godot 4.7.2，或用 GODOT_BIN 指定可执行文件路径。"
exit 1
