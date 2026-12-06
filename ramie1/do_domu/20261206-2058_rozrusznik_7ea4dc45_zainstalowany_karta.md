zrodlo: okno Ramienia 1, zdanie twórcy wpisane 06.12.2026 ok. 20:25
cytat: Zainstaluj rozrusznik z FLOW na ramie1 — zgadzam się.
twierdzenie: zgoda twórcy na kroki 2–3 instrukcji INSTALACJA_rozrusznika_7ea4dc45.md jest w oknie
liczba: -
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: worktree C:\KRONOS_rozrusznik_spr_7ea4dc45 i origin/eksperyment/przeplyw (d5d24d2), 06.12.2026 ok. 20:26
cytat: rozrusznik.ps1 = 7ea4dc4520598ee1f3f2351e02372a483c0fb5b1; instaluj.ps1 = 5f52c4e98ad806517c5608e90b32b358d78f47ba
twierdzenie: krok 1 powtórzony przed instalacją: oba odciski zgodne w worktree i na origin
liczba: 2
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: instaluj.ps1 -Maszyna ramie1 z worktree, 06.12.2026 20:26–20:32, exit=0
cytat: [20:32:59] ZAINSTALOWANY: ramie1 · TORY: 50/50 · skrypt EB04421B · tetno w ramie1/do_domu/TETNO.md w ciagu 2 min
twierdzenie: krok 2: instalator przeszedł; tory T01–T50 wszystkie OK, skrypt skopiowany, zadanie zarejestrowane
liczba: 50
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: git hash-object C:\KRONOS_rozrusznik\rozrusznik.ps1 i akcja zadania KRONOS_rozrusznik, 06.12.2026 ok. 20:55
cytat: 7ea4dc4520598ee1f3f2351e02372a483c0fb5b1; -File "C:\KRONOS_rozrusznik\rozrusznik.ps1" -Maszyna ramie1; Last=20:51:59 Result=0
twierdzenie: zadanie chodzi już na 7ea4dc45; pierwszy bieg z Harmonogramu bez błędu, stan.json: bledy=0 siec=ok
liczba: 0
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: ramie1/do_domu/TETNO.md (0f7133a) i stan.json, rozrusznik.ps1 l.25 i l.728, 06.12.2026 ok. 20:55
cytat: wersja=f74401b2 biegi=100; "tetno": "2026-12-06"; if ($st.tetno -ne (Get-Date -Format 'yyyy-MM-dd'))
twierdzenie: TETNO raz na dobę, dzisiejsze już było o 00:01; nowa linia wersja= dopiero 07.12 ok. 00:01, oczekiwane eb04421b
liczba: 1
status: ZE ŹRÓDŁA PIERWOTNEGO
nie znaleziono: linii wersja=eb04421b w TETNO.md na 06.12 20:58 (napis instalatora „w ciagu 2 min” nie zgadza się z regułą raz na dobę).
