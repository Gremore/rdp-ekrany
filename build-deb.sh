#!/bin/bash
# Buduje paczkę: ./build-deb.sh 1.0.0  →  dist/rdp-ekrany_1.0.0_all.deb
set -euo pipefail
umask 022
WERSJA="${1:?Podaj wersję, np. ./build-deb.sh 1.0.0}"
cd "$(dirname "$0")"
B=build/rdp-ekrany
rm -rf build && mkdir -p "$B/DEBIAN" dist
sed "s/@VERSION@/$WERSJA/" debian/control > "$B/DEBIAN/control"
install -Dm755 rdp-ekrany "$B/usr/bin/rdp-ekrany"
install -Dm755 rdp-tray "$B/usr/bin/rdp-tray"
install -Dm644 data/rdp-ekrany.desktop "$B/usr/share/applications/rdp-ekrany.desktop"
install -Dm644 data/rdp-tray.desktop "$B/etc/xdg/autostart/rdp-tray.desktop"
install -Dm644 data/serwery.example.json "$B/usr/share/doc/rdp-ekrany/serwery.example.json"
install -Dm644 README.md "$B/usr/share/doc/rdp-ekrany/README.md"
install -Dm644 LICENSE "$B/usr/share/doc/rdp-ekrany/copyright"
# plik w /etc → dpkg zachowa zmiany użytkownika przy aktualizacji
echo /etc/xdg/autostart/rdp-tray.desktop > "$B/DEBIAN/conffiles"
dpkg-deb --root-owner-group --build "$B" "dist/rdp-ekrany_${WERSJA}_all.deb"
