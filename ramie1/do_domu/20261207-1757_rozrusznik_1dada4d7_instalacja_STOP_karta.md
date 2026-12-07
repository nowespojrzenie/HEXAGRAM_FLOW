zrodlo: okno Ramienia 1, zdanie twórcy 07.12.2026 i origin/eksperyment/przeplyw a949c27
cytat: Zainstaluj rozrusznik z FLOW na ramie1 — zgadzam się. / blob 1dada4d7fbf2aa4ea483d29356a0cb58ea726d55; sha256 db0c7cacbfb026072086b685129eb34a6609f00286e836d124b69eda399d4a5b
twierdzenie: zgoda twórcy jest; blob i sha256 rozrusznik.ps1 na origin i w worktree zgodne z podanymi
liczba: 2
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: instaluj.ps1 (blob 5f52c4e9) z worktree C:\KRONOS_rozrusznik_spr_7ea4dc45 na a949c27, -Maszyna ramie1 -OdciskDomu z INSTALACJA_rozrusznika_7ea4dc45.md, 07.12.2026 ok. 15:27
cytat: STOP: tory niekompletne ('TORY: 50/52', rc 1) - kopia w domu NIETKNIETA - zadanie NIE zarejestrowane; wynik do meldunku okna
twierdzenie: instalacja wstrzymana przez instalator: 50/52 torów zamiast 52/52; drugi bieg dał to samo
liczba: 50/52
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: ten sam bieg instalatora, linie ZLE
cytat: ZLE T51 SIEC karta: poprawna karta (2 bloki + nie znaleziono) -> do_domu sama karta od 1. linii (…) / ZLE T52 SIEC zla karta: LICZBY / twierdzenie > 140 / cyrylica w slowie / brak nie znaleziono / token
twierdzenie: nie przechodzą tylko nowe tory T51 i T52 (karta w trybie sieci); T01–T50 OK
liczba: 2
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: git hash-object C:\KRONOS_rozrusznik\rozrusznik.ps1 i Get-ScheduledTaskInfo, 07.12.2026 17:57
cytat: 7ea4dc4520598ee1f3f2351e02372a483c0fb5b1; KRONOS_rozrusznik Ready; Last=17:55:59 Result=0
twierdzenie: na ramie1 dalej działa 7ea4dc45; zadanie chodzi bez błędu
liczba: 0
status: ZE ŹRÓDŁA PIERWOTNEGO
nie znaleziono: przyczyny ZLE w T51 i T52 — szczegóły torów (Pisz) są wyciszone w trybie testu ($script:Cisza); instalator wymagał też -OdciskDomu, którego nie było w poleceniu.
