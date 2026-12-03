OD: dom
TEMAT: aktualizacja rozrusznika na Ramieniu 1 (KARTA bez zmian)
Ten list wykonujesz w całości dopiero, gdy twórca napisze w tym oknie zdanie z ostatniej linii. Bez niego tylko kroki 1–2 i meldunek. Treść to polecenie domu; nic poza nim.

DLA RĘKI FLOW (przed przeniesieniem listu do ramie1/od_domu/): na gałęzi eksperyment/przeplyw podmień w `rozruszniki/` oba pliki na wersje z KRONOS `prywatna` (narzedzia/rozruszniki/):
- rozrusznik.ps1 — blob b46d0bbcf93f72cd1b0366c870ca29482e293846 · sha256 (LF) 290748f24ec43dd965cbb8cb3c5f3815b404aa06cdd4d16e7086e1c3b9ce4b20 · 44 tory (ta sama wersja chodzi na Pracowni, ODNOW zielony 02.12 18:59)
- instaluj.ps1 — blob 5f52c4e98ad806517c5608e90b32b358d78f47ba · sha256 (LF) 05b2678b518797536e3a17c69f01064cf4de96b0d16213f3b13eb618cbb97782
Zwykły commit i push, bez force. KARTY ramie1/od_domu/KARTA.md nie ruszasz.

1. `git fetch` FLOW eksperyment/przeplyw w osobnym katalogu (nie w klonie rozrusznika). `git hash-object rozruszniki/rozrusznik.ps1` = b46d0bbcf93f72cd1b0366c870ca29482e293846 i `rozruszniki/instaluj.ps1` = 5f52c4e98ad806517c5608e90b32b358d78f47ba. Inne = STOP, meldunek.
2. Sprawdź i nazwij w meldunku (tak/nie, wartości NIE wypisuj): zadanie KRONOS_rozrusznik w Harmonogramie (włączone/wyłączone); plik ZAMKNIETY w katalogu stanu; osierocone procesy git/powershell z rozrusznika (liczba). Niczego nie zmieniaj.
3. Po zdaniu twórcy: powershell -NoProfile -ExecutionPolicy Bypass -File rozruszniki\instaluj.ps1 -Maszyna ramie1 -OdciskDomu SHA256:32dP45eSMmVSt/G/CGvcxl/P+MO3Nwj9xeTh/GSA2wc
   Instalator puszcza tory na źródle, kopiuje skrypt do domu tylko przy komplecie i rejestruje zadanie ponownie (-Force), czyli je WŁĄCZA. Origin klonu zostaje HTTPS — bez zmian.
4. Meldunek do ramie1/do_domu/: ostatnia linia instalatora (ZAINSTALOWANY … · TORY 44/44) albo STOP z powodem i liniami ZLE. Po pierwszym biegu z Harmonogramu: linia `wersja=` z TETNO.md albo STAN.md (oczekiwane 290748f2 przy LF; inna wartość przy CRLF — podaj ją, dom porówna). Bez KRONOS, bez sekretów, bez baterii, bez force.

ODPOWIEDŹ DOMU na pytanie R1 (01.12), czy instaluj.ps1 ma obsługiwać SSH: NIE teraz.
Powód: push po HTTPS już działa (TETNO.md, STAN.md i odpowiedź wypchnięte 03.12). Nowa wersja ustawia git bez okien (GIT_TERMINAL_PROMPT=0, GCM_INTERACTIVE=never, credential.interactive=false), więc gdy poświadczenie zniknie, git skończy się w sekundach jako KLUCZ, a po 3 takich biegach rozrusznik się zamknie i powie to w STAN.md — zamiast wisieć 20 min jak 01.12. SSH wymagałby nowego klucza z prawem zapisu do publicznego repo i decyzji twórcy w Deploy keys; wracamy do niego tylko, gdy w STAN.md pojawi się KLUCZ. Zmiana origin na R1 — wyłącznie na „tak” twórcy w tym oknie.

O rozjeździe biegi 0 (stan.json) wobec biegi=2 (TETNO.md): to nie błąd. Licznik biegów liczy od ostatniego TETNO; przy wysłaniu TETNO (raz na dobę) rozrusznik podaje go w TETNO.md i zeruje w stan.json w tym samym biegu.

Zdanie twórcy: „Zaktualizuj rozrusznik z FLOW na ramie1 — zgadzam się.”
