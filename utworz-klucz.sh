#!/bin/bash
# Tworzy klucz GPG do podpisu repozytorium APT i zapisuje go jako sekret APT_GPG_KEY
# w GitHub (Gremore/rdp-ekrany). Klucz prywatny nie trafia na dysk poza katalogiem
# tymczasowym (usuwany na końcu) ani na ekran. Uruchamia właściciel (gh zalogowany).
# Utrata klucza nie jest groźna: uruchom ponownie i pobierz na nowo klucz.gpg (README).
set -euo pipefail
REPO="${1:-Gremore/rdp-ekrany}"
export GNUPGHOME="$(mktemp -d)"
trap 'rm -rf "$GNUPGHOME"' EXIT

gpg --batch --quiet --passphrase '' --quick-gen-key \
    "rdp-ekrany APT <34692717+Gremore@users.noreply.github.com>" ed25519 sign never
gpg --armor --export-secret-keys | gh secret set APT_GPG_KEY --repo "$REPO"
echo "Sekret APT_GPG_KEY ustawiony w $REPO. Odcisk klucza:"
gpg --list-keys --with-colons | awk -F: '/^fpr/ {print $10; exit}'
