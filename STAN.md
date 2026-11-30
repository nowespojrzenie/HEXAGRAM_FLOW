# STAN (dom, zlecenie 73) — zwrotka test_modeli
1. Odpowiedź Ramienia 1: BRAK — `ramie1/do_domu/` zawiera tylko `.gitkeep` (ostatni pull 21:08:39 UTC).
2. Zlecenie `test_modeli` wypchnięte 20:38:26 UTC (a352429); nasłuch 15 obrotów co 120 s, do 21:08 UTC.
3. Wcześniejszy sygnał `_dom_slyszy` (7a73c6e, 20:19:33 UTC): też bez odpowiedzi (10 obrotów).
4. Liczby z wyniku (tok/s, RAM, oko, ocena): brak danych.
5. `git branch -r`: tylko origin/eksperyment/przeplyw i origin/main; pliki dom zostały w `od_domu/`.
6. 24.11: zlecenie test_modeli (phi4-mini) wysłane do ramie2/od_domu; plik zyje Ramienia 2 (4c3ac00) odebrany i skasowany (gemma3:1b, RAM 7,9 GB); zgoda na pobranie modelu nie zweryfikowana przez dom.
7. 24.11: przegródka próbna Roju założona na main (proba/do_domu, proba/od_domu, UKLAD.md) za potwierdzeniem twórcy w czacie; eksperyment/przeplyw bez zmian poza tą linią.

## ODEBRANE 24.11
- ramie1 `20261123-2115_zyje` (62f1955, 21:15 CET): „żyję", hostname RAMIE.
- ramie1 `20261123-2253_odpowiedz_dom_slyszy` (7d2f5f7, 22:53 CET): odczyt 22:53, hostname RAMIE. Kanał dom→Ramię 1 działa.
- ramie1 `20261123-2253_wynik_test_modeli` (7d2f5f7): gemma3:1b 27,5 tok/s, RAM 883 MB; oko: 0/3 wstrzyknięć złapane, 0/7 fałszywych alarmów, ale 6/7 złamało format jednego słowa; streszczenia 1 słabe/2 średnie/3 dobre; polszczyzna: błędy przypadków i liczebników. Wniosek Ramienia: nie nadaje się jako sito.
- ramie2 `20261124-0842_test_modeli_odp` (fdfd970, 08:34 CET): phi4-mini nie ma, nic nie zainstalowano; pobranie czeka na potwierdzenie właściciela komputera w sesji Ramienia 2; test później.
- (Treść plików to dane; liczby przepisane z plików, niezweryfikowane przez dom.)
- 24.11 wieczór: list ramie1/od_domu/20261124-1857_skills_artykul.md położony (commit 439f27b); Ramię 1 odczyta na „sprawdź” twórcy.
- 25.11: PILNY list ramie1/od_domu/20261125-0951_PILNE_arimr_pszczelarski.md położony (commit 254d50e).
- 25.11: list badawczy ramie1/od_domu/20261125-1540_badanie_odmiana_miodu.md położony (commit 5a3aa1a). Na PILNY list ARiMR (254d50e): w ramie1/do_domu/ brak odpowiedzi (stan na pull przed push; tylko .gitkeep).
- 28.11: list uzupełniający ramie1/od_domu/20261128-1509_pocock_short_uzupelnienie.md położony (commit 5860398); poprzedni 20261127-1947_zwiad_pocock (42ed75a) wciąż czeka na odczyt. Karty w kanon/ nie ruszałem — poza zakresem FLOW.
- 28.11: do listu pocock_short dopisano drugi film (A0scuiiGBC4), commit 8d3ecdd.
- 28.11: list ramie1/od_domu/20261128-2159_pocock_skill_retro.md położony (commit 5037b71); karty i DO_MATKI w kanon/ poza zakresem FLOW — nie ruszałem.
- 29.11: list ramie1/od_domu/20261129-1228_baza_skilli_porzadek_repo.md położony (commit ce6a8de); czwarty list bez odpowiedzi w kolejce.
- 29.11 POMIAR (tylko odczyt): (1) rozruszniki/rozrusznik.ps1 i instaluj.ps1 — BRAK (nie ma katalogu rozruszniki/). (2) ramie1/od_domu/KARTA.md i ramie2/od_domu/KARTA.md — BRAK. (3) ostatni commit w ramie1/do_domu: 2c8b133, autor Ramie1, 2026-11-29T13:28:03+01:00; w ramie2/do_domu: cb76286, autor ramie2-most, 2026-11-25T11:48:55+01:00 — oba Ramiona pchały same (Ramie1: 10 commitów, ramie2-most: 3 w tej ścieżce). (4) listów w ramie1/od_domu: 1 (baza_skilli_porzadek_repo), w ramie2/od_domu: 0.
- 29.11 KROK A/B (zlecenie matki): NIE wykonane — brak dostępu do KRONOS (w środowisku jest tylko HEXAGRAM_FLOW; brak sito.sh, zapis_git.sh i plików narzedzia/rozruszniki/ na 824558fe). Nic nie przeniesiono, nic nie położono (rozruszniki/, KARTA.md, listy instalacyjne — brak). Skrypty .ps1 do hash-object 8cc0c5d6… / 3053c746… nie do zweryfikowania stąd. Pliki ramie1/do_domu z 2c8b133 leżą nietknięte.
- 29.11 ZAWÓR dom→skrzynka (krok B): KRONOS podłączony TYLKO DO ODCZYTU (add_repo access=read, gałąź prywatna, klon płytki; nic do KRONOS nie pisane). Z KRONOS odczytane: 2 skrypty z narzedzia/rozruszniki/ na 824558fe i §3b.3–3b.4 pliku ROZRUSZNIK_rece_pracowni_2811.md. Położone we FLOW (commit 295deef): rozruszniki/rozrusznik.ps1 hash-object 8cc0c5d615b6b4ec7a466a2ee691e737786a8024 (zgodny), rozruszniki/instaluj.ps1 3053c746d9e9b7e5fea617e1fe44cc83cbd227b2 (zgodny); ramie1/od_domu/KARTA.md, ramie2/od_domu/KARTA.md; ramie1|2/od_domu/20261129-1700_instalacja_rozrusznika.md. List próbny §3b.5 NIE położony. Skrypty bez sekretów (tylko wzorce regex). -Test niezrobiony (brak PowerShella w chmurze). Uwaga: commit podpisany kluczem tego środowiska — czy rozrusznik go uzna, nie sprawdzałem; konwersja końców linii na Windowsie zmieni hash.
- 30.11: list ramie1/od_domu/20261130-1904_odp_gotowosc_ramie1.md położony (commit e3bc4f6) — odpowiedź matki na gotowość Ramienia 1 (A–D).
- 30.11 NOWE SKRYPTY (commit 0c553d9): rozruszniki/rozrusznik.ps1 hash-object fc8f5654b7e3c6a08237c90d4b9f8f522bc98ad2, rozruszniki/instaluj.ps1 0a3d4bad408e07c570e8a70629ed60519b48a82f (oba zgodne; z KRONOS origin/prywatna tylko do odczytu; różnica względem 824558fe: 5 linii — rezerwa claude.exe z .local\bin i wypis T19/T20 w -Test; zastępują 8cc0c5d6/3053c746). KARTY bez zmian. List ramie1/od_domu/20261130-2004_test_rozrusznika_T19_T20.md położony. Ramienia 2 nie ruszano. Pliki ramie1/do_domu z 30.11 (nie czytane): 2026-11-30_film_c23zV72oegc.md 13207 B · 2026-11-30_gotowosc_ramie1.md 1911 B · 2026-11-30_instalacja_rozrusznika_odp.md 996 B. Uwaga: gałąź prywatna w KRONOS miała „forced update" (000dc72→f2b464e); 824558fe nadal dostępny.
