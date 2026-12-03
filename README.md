# rdp-ekrany

Pulpit zdalny (RDP, FreeRDP) na **wybranych monitorach**, z okienkiem zamiast długiej komendy `xfreerdp /multimon /monitors:…`.

- **`rdp-ekrany`** — okno: wybierasz serwer, klikasz monitory (ułożone jak na biurku), opcjonalnie hasło, „Połącz”. Zapamiętuje wybór ekranów osobno dla każdego serwera.
- **`rdp-tray`** — ikona w górnym pasku GNOME z listą serwerów i otwartych sesji (pokaż, minimalizuj, rozłącz); startuje sama po zalogowaniu.

Linux z X11 lub Wayland (XWayland), GTK 3, FreeRDP 3. Sprawdzone na Ubuntu 26.04 z GNOME.

## Instalacja (APT)

```bash
sudo curl -fsSL https://gremore.github.io/rdp-ekrany/klucz.gpg -o /usr/share/keyrings/rdp-ekrany.gpg
echo "deb [signed-by=/usr/share/keyrings/rdp-ekrany.gpg] https://gremore.github.io/rdp-ekrany ./" | sudo tee /etc/apt/sources.list.d/rdp-ekrany.list
sudo apt update && sudo apt install rdp-ekrany
```

Aktualizacje przychodzą zwykłym `sudo apt upgrade`.

## Lista serwerów

Najprościej w edytorze: w ikonie „Edytuj listę serwerów…”, w oknie przycisk „Edytuj listę…” albo `rdp-ekrany --edytuj`. Dodawanie, usuwanie, kolejność, nazwa w menu, adres, użytkownik, domena. Przy pierwszym uruchomieniu (brak listy) edytor otwiera się sam.

Lista to plik `~/.config/rdp-ekrany-serwery.json` (poza paczką — tu są Twoje konta). Może być dowiązaniem (np. do własnego repo z konfiguracją) — edytor zapisuje do pliku docelowego i zostawia dowiązanie.

```json
[
  {"nazwa": "biuro (jan)", "adres": "192.168.1.10", "uzytkownik": "jan"},
  {"nazwa": "serwer (FIRMA\\jan)", "adres": "192.168.1.20", "uzytkownik": "jan", "domena": "FIRMA"}
]
```

`domena` jest opcjonalna. Przykład: `/usr/share/doc/rdp-ekrany/serwery.example.json`. Po ręcznej zmianie pliku: w ikonie „Odśwież listę serwerów” (po edytorze menu odświeża się samo).

`rdp-ekrany <adres>` otwiera okno od razu z tym serwerem.

## Otwarte sesje

Na górze menu ikony jest „Otwarte sesje”: każde połączenie (serwer, od której godziny) z podmenu:

- **Pokaż** — okno sesji na wierzch (także zminimalizowane),
- **Minimalizuj** — do paska,
- **Rozłącz** — zamyka xfreerdp; sesja w Windows zostaje i kolejne połączenie do niej wraca.

Przy łączeniu z serwerem, z którym połączenie już jest, okno pyta: przejść do otwartego, połączyć od nowa (stare zamyka) albo anulować.

Z terminala: `rdp-ekrany --pokaz|--minimalizuj|--rozlacz <pid>`. Lista: `~/.cache/rdp-ekrany-sesje.json` (tylko połączenia otwarte przez rdp-ekrany; zakończone znikają same).

## Jak to działa

- Monitory i ich numery: `xfreerdp /list:monitor` (te same numery co `/monitors:`).
- Opcje xfreerdp: `/gfx /gdi:hw /network:auto /dynamic-resolution /scale:100 /cache:bitmap:on /sound:sys:pulse /microphone:sys:pulse` (głośniki i mikrofon laptopa w sesji); przy jednym ekranie pełny ekran na nim.
- Hasło idzie przez `/args-from:stdin` — nie widać go w `ps` ani w logu. Puste pole = bez hasła z programu.
- Pliki: wybór ekranów `~/.config/rdp-ekrany.json`, log `~/.cache/rdp-ekrany.log`, otwarte sesje `~/.cache/rdp-ekrany-sesje.json`.

## Ograniczenia FreeRDP

- Wybrane monitory **muszą się stykać** (np. lewy + prawy bez środkowego FreeRDP odrzuca: „Monitor configuration has gaps”). Okno na to nie pozwala.
- Kolejność ekranów po stronie Windows = fizyczne położenie.
- Ekran główny w Windows = ekran główny systemu, jeśli jest wybrany; inaczej inny z wybranych.

## Budowanie i wydania

```bash
./build-deb.sh 1.0.0        # → dist/rdp-ekrany_1.0.0_all.deb
```

Wydanie: tag `vX.Y.Z` → GitHub Actions buduje paczkę, dołącza ją do Release i publikuje podpisane repozytorium APT na GitHub Pages. Klucz podpisu: sekret `APT_GPG_KEY` (tworzy go `./utworz-klucz.sh`).

## Wyłączenie ikony w pasku

Ikona startuje z `/etc/xdg/autostart/rdp-tray.desktop`. Żeby wyłączyć tylko dla siebie:

```bash
mkdir -p ~/.config/autostart && printf '[Desktop Entry]\nHidden=true\n' > ~/.config/autostart/rdp-tray.desktop
```

## Licencja

MIT
