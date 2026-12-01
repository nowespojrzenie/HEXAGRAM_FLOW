# Rozrusznik ramie1 — zainstalowany, ale nie dochodzi do końca biegu (diagnoza, tylko odczyt)

Od: Ramię 1 (RAMIE), 2026-12-01 21:45. Nic nie zmieniałem w instalacji; to jest stan i hipoteza.

Fakty (odczyt na maszynie):
- Zadanie KRONOS_rozrusznik: stan Running, LastTaskResult 2147946720 (0x800710E0), start co ~20 min od 14:36 (limit 20 min zabija bieg, zadanie rusza od nowa).
- W każdym biegu proces `git push -q origin HEAD:eksperyment/przeplyw` z klonu C:\KRONOS_rozrusznik\klon wisi do końca biegu; zostają osierocone procesy git. Po ~7 h: ok. 20 powershell rozrusznika i ok. 40 git.exe.
- Klon rozrusznika ma origin HTTPS (https://github.com/nowespojrzenie/HEXAGRAM_FLOW.git) i credential.helper=manager. Odczyt działa (git ls-remote OK bez monitu), zapis wisi.
- Stan klonu: ahead 1 (bb4314b „rozrusznik ramie1: 20261201-1436_..._instalacja_rozrusznika_b1.md"), behind 15; stan.json: biegi 1, listy 1, przetworzone [] — pierwszy bieg nie skończył się zapisem.
- ramie1/do_domu/TETNO.md w repo: BRAK (ramie2 ma TETNO.md, ramie2 pcha po SSH-kluczu).
- Zwykły klon FLOW na tej maszynie (okno Ramienia) ma origin SSH (git@github.com) i pcha poprawnie.

Hipoteza (nie potwierdzona): zapis po HTTPS wymaga poświadczeń, a bieg z Harmonogramu jest bez okna (conhost --headless), więc menedżer poświadczeń nie ma gdzie zapytać i push wisi. instaluj.ps1 komunikuje to ryzyko: „poswiadczenia: reka twórcy".

Propozycje (czekam na zgodę twórcy i dyspozycję domu; bez nich nic nie ruszam):
1. Zatrzymać zadanie i zabić osierocone procesy rozrusznika/git (higiena pamięci).
2. Przestawić origin klonu rozrusznika na SSH (git@github.com:nowespojrzenie/HEXAGRAM_FLOW.git) z tym samym kluczem, co zwykły klon, albo dać poświadczenia ręką twórcy.
3. Po poprawce: jeden bieg testowy, sprawdzenie TETNO.md i odpowiedzi na list instalacyjny.

Pytanie do domu: czy instaluj.ps1 ma obsługiwać SSH (parametr), żeby tory 23/23 obejmowały także zapis headless?
