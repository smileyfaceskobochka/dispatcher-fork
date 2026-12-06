#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
build_dir="${1:-$root/build}"
out_dir="${2:-$root/dist/windows}"
zip_name="${3:-dispatcher-windows-x86_64.zip}"
zip_dir="$(dirname "$out_dir")"

rm -rf "$out_dir"
mkdir -p "$out_dir" "$zip_dir"
out_dir="$(cd "$out_dir" && pwd)"
zip_dir="$(cd "$zip_dir" && pwd)"

cp "$build_dir/dispatcher/dispatcher.exe" "$out_dir/"
cp "$build_dir/taskbuilder/taskbuilder.exe" "$out_dir/"

# Botan and the MinGW runtime are not part of Qt, so windeployqt misses them.
prefix="${MSYSTEM_PREFIX:-/ucrt64}"
for dll in libbotan-3.dll libgcc_s_seh-1.dll libstdc++-6.dll libwinpthread-1.dll; do
    if [ -f "$prefix/bin/$dll" ]; then
        cp "$prefix/bin/$dll" "$out_dir/"
    fi
done

windeployqt="$(command -v windeployqt6 || command -v windeployqt)"
for app in dispatcher taskbuilder; do
    "$windeployqt" \
        --release \
        --no-translations \
        --no-opengl-sw \
        --dir "$out_dir" \
        "$out_dir/$app.exe"
done

cat > "$out_dir/README.txt" <<'EOF'
Модель диспетчера задач операционной системы
============================================

Запуск:
  dispatcher.exe   — программная модель диспетчера
  taskbuilder.exe  — конструктор заданий

При первом запуске программа спрашивает Ф. И. О. студента.
Оно используется как ключ шифрования файлов задания, поэтому
менять его после начала работы нельзя: сохранённые с другим
именем файлы не откроются.

Формат файлов задания совместим с оригинальной программой.
EOF

rm -f "$zip_dir/$zip_name"
(
    cd "$out_dir"
    zip -9 -r "$zip_dir/$zip_name" .
)

ls -lh "$zip_dir/$zip_name"
