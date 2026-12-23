#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

trap 'rm -f moc_plugin.cpp moc_osdwindow.cpp' EXIT

MOC=$(command -v moc-qt6 2>/dev/null || command -v /usr/lib/qt6/moc 2>/dev/null || command -v moc 2>/dev/null || true)

if [ -z "$MOC" ]; then
    echo "Error: Qt 6 'moc' not found." >&2
    exit 1
fi

read -r -a QT_INC <<< "$(pkg-config --cflags-only-I Qt6Core)"
read -r -a QT_CFLAGS <<< "$(pkg-config --cflags Qt6Quick Qt6Qml Qt6Core Qt6Gui Qt6DBus)"
read -r -a QT_LIBS <<< "$(pkg-config --libs Qt6Quick Qt6Qml Qt6Core Qt6Gui Qt6DBus)"

"$MOC" "${QT_INC[@]}" plugin.h -o moc_plugin.cpp
"$MOC" "${QT_INC[@]}" -I/usr/include/PlasmaQuick osdwindow.h -o moc_osdwindow.cpp

g++ -Wall -Wextra -fPIC -shared ${CXXFLAGS:--O2} -std=c++20 \
  -I. \
  -I/usr/include/PlasmaQuick \
  -I/usr/include/Plasma \
  -I/usr/include/KF6/KWindowSystem \
  -I/usr/include/KF6 \
  "${QT_CFLAGS[@]}" \
  osdwindow.cpp moc_osdwindow.cpp plugin.cpp moc_plugin.cpp \
  -o ../libplasmashell_osd.so \
  ${LDFLAGS:-} \
  -Wl,--as-needed \
  "${QT_LIBS[@]}" \
  -lPlasmaQuick

echo "Build successful -> ../libplasmashell_osd.so"
