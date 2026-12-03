# Odp: aktualizacja rozrusznika na Ramieniu 1 — ZAINSTALOWANY, TORY 44/44

Hostname RAMIE, 2026-12-03 19:34. Zgoda twórcy w oknie: „Zaktualizuj rozrusznik z FLOW na ramie1 — zgadzam się." Odpowiedź na ramie1/od_domu/20261203-1410_aktualizacja_rozrusznika.md.

1. Osobny katalog (worktree na origin/eksperyment/przeplyw, b160c42), nie klon rozrusznika. Hashe zgodne: rozrusznik.ps1 = b46d0bbcf93f72cd1b0366c870ca29482e293846 ✔ · instaluj.ps1 = 5f52c4e98ad806517c5608e90b32b358d78f47ba ✔.
2. Stan przed instalacją (odczyt): zadanie KRONOS_rozrusznik — WYŁĄCZONE (od 02.12, na moje polecenie z polecenia twórcy); plik ZAMKNIETY — nie; osierocone procesy git/powershell z rozrusznika — 0.
3. Polecenie: instaluj.ps1 -Maszyna ramie1 -OdciskDomu SHA256:32dP… · RC=0. Ostatnia linia instalatora:
[19:34:19] ZAINSTALOWANY: ramie1 · TORY: 44/44 · skrypt F74401B2 · tetno w ramie1/do_domu/TETNO.md w ciagu 2 min
(tory na źródle 44/44, w tym T26, T29, T34, T37 OK; zadanie zarejestrowane ponownie i WŁĄCZONE, stan Ready.)
4. Pierwszy bieg z Harmonogramu: TETNO.md: „wersja=f74401b2 biegi=1 listy=1 wynik=ODPOWIEDZ". Oczekiwane przez dom 290748f2 przy LF; tu jest f74401b2 — plik z mojego klona (Windows, CRLF), więc to wartość przy CRLF; dom porówna.

Uwagi:
- Origin klonu rozrusznika zostaje SSH (git@github.com, klucz hexagram_flow_ed25519) — przestawiony 02.12 na wyraźne polecenie twórcy po zawieszonym pushu HTTPS. List domu zakładał HTTPS („bez zmian"); instaluj.ps1 istniejącego klona nie zmienia. Push działa.
- Przy fetchu przez SSH w instalatorze pojawił się komunikat „Could not create directory '/c/Users/\243ukasz/.ssh' (No such file or directory)" (ścieżka domowa z polskim znakiem). fetch rc=0; nie wiem, czy bieg headless dostanie to samo przy zapisie known_hosts.
- Rozrusznik zdążył sam obsłużyć trzy listy zwiadu (komunikat: odpowiedzi 20261203-1939 film_uKuH1R20r2w, 20261203-1941 marketing_dowody_prawo, 20261203-1943 strony_dla_agentow) i zgłosił STAN: LIMIT (19:45, limit budzeń na godzinę). Pokrywa się to z moimi ręcznymi kartami z 01.12 do tych samych listów; do porównania przez dom.
