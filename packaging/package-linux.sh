#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
build_dir="${1:-$root/build}"
out_dir="${2:-$root/dist/linux}"
tools_dir="${LINUXDEPLOY_DIR:-$root/.cache/linuxdeploy}"

mkdir -p "$out_dir" "$tools_dir"
out_dir="$(cd "$out_dir" && pwd)"
build_dir="$(cd "$build_dir" && pwd)"

linuxdeploy_url="${LINUXDEPLOY_URL:-https://github.com/linuxdeploy/linuxdeploy/releases/download/1-alpha-20251107-1/linuxdeploy-x86_64.AppImage}"
linuxdeploy_qt_url="${LINUXDEPLOY_QT_URL:-https://github.com/linuxdeploy/linuxdeploy-plugin-qt/releases/download/1-alpha-20250213-1/linuxdeploy-plugin-qt-x86_64.AppImage}"

if [ ! -x "$tools_dir/linuxdeploy" ]; then
    curl -L --fail -o "$tools_dir/linuxdeploy" "$linuxdeploy_url"
    chmod +x "$tools_dir/linuxdeploy"
fi

if [ ! -x "$tools_dir/linuxdeploy-plugin-qt" ]; then
    curl -L --fail -o "$tools_dir/linuxdeploy-plugin-qt" "$linuxdeploy_qt_url"
    chmod +x "$tools_dir/linuxdeploy-plugin-qt"
fi

export PATH="$tools_dir:$PATH"
real_qmake="${QMAKE:-$(command -v qmake6 || command -v qmake)}"
export APPIMAGE_EXTRACT_AND_RUN=1
export NO_STRIP=1

# linuxdeploy copies every plugin from QT_INSTALL_PLUGINS and fails when one of
# them has an unresolved optional dependency (common for KDE plugin packages).
# Expose a filtered plugin tree through a qmake wrapper instead.
real_plugins="$("$real_qmake" -query QT_INSTALL_PLUGINS)"
plugin_dir="$tools_dir/qt-plugins"
rm -rf "$plugin_dir"
mkdir -p "$plugin_dir"
while IFS= read -r plugin; do
    if ldd "$real_plugins/$plugin" 2>/dev/null | grep -q 'not found'; then
        continue
    fi
    mkdir -p "$plugin_dir/$(dirname "$plugin")"
    ln -sf "$real_plugins/$plugin" "$plugin_dir/$plugin"
done < <(cd "$real_plugins" && find . -name '*.so' -type f -printf '%P\n')

qmake_wrapper="$tools_dir/qmake"
cat > "$qmake_wrapper" <<EOF
#!/usr/bin/env bash
if [ "\$1" = "-query" ] && [ "\$#" -eq 2 ] && [ "\$2" = "QT_INSTALL_PLUGINS" ]; then
    echo "$plugin_dir"
elif [ "\$1" = "-query" ]; then
    "$real_qmake" "\$@" | sed "s|^QT_INSTALL_PLUGINS:.*|QT_INSTALL_PLUGINS:$plugin_dir|"
else
    exec "$real_qmake" "\$@"
fi
EOF
chmod +x "$qmake_wrapper"
export QMAKE="$qmake_wrapper"

for app in dispatcher taskbuilder; do
    appdir="$build_dir/appimage-$app"
    rm -rf "$appdir"

    (
        cd "$out_dir"
        linuxdeploy \
            --appdir "$appdir" \
            --executable "$build_dir/$app/$app" \
            --desktop-file "$root/$app.AppDir/$app.desktop" \
            --icon-file "$root/icon/svg/$app.svg" \
            --plugin qt \
            --output appimage
    )
done

ls -lh "$out_dir"/*.AppImage
