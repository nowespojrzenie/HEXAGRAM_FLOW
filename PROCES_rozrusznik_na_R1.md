# PROCES — wgranie rozrusznika na Ramię 1 przez FLOW (jedno drzewo)

Stan: złożone 09.12 z tego, co faktycznie zadziałało (instalacje 06.12 → 09.12), bez nowych kroków z głowy. Ostatnia udana droga: KRONOS 5c471fefb → FLOW d8afc66 → instalacja 09.12 15:45–15:54, TORY 57/57 (karta `ramie1/do_domu/20261209-1555_rozrusznik_ac2d53db_zainstalowany_karta.md`).

| # | krok | wykonawca | komenda / czynność | bramka | czas (ostatnio) |
|---|------|-----------|--------------------|--------|-----------------|
| 1 | Zmiana skryptu + tory | zl91 (KRONOS) | commit `narzedzia/rozruszniki/rozrusznik.ps1` + zwrotka w `ROZRUSZNIK_rece_pracowni_2811.md` z blobem i sha256 | tory w chmurze NIEURUCHOMIONE (brak pwsh) — wyjdą dopiero na R1 | NIEZMIERZONE |
| 2 | Odbiór i zlecenie dowozu | matka | wiadomość „ruszaj” do ręki FLOW z sha commita KRONOS, blobem i sha256 | odcisk podany przez matkę | NIEZMIERZONE |
| 3 | Dowóz do FLOW (droga A) | ręka FLOW | `git show <sha>:narzedzia/rozruszniki/rozrusznik.ps1 > plik`; `git hash-object plik`; `sha256sum plik`; kopia do `rozruszniki/rozrusznik.ps1`; commit `FLOW: rozrusznik.ps1 z KRONOS <sha> (blob <hash>)`; zwykły push `eksperyment/przeplyw` | blob (`git hash-object`) zgodny PRZED i PO; sha256 tylko z dopiskiem „LF”; inny = nie kłaść, linia do matki; w pliku brak imion i kluczy | kilka minut |
| 4 | Zgoda: blok dla twórcy | okno prowadzące proces (nie matka) pisze blok; twórca wkleja go w oknie mostu R1, jednym blokiem | szablon niżej (pola `<sha>`, `<blob>`) | zdanie twórcy w oknie mostu R1 | NIEZMIERZONE |
| 5 | Instalacja na R1 | okno R1 | osobny worktree na `origin/eksperyment/przeplyw`; `git hash-object rozruszniki/rozrusznik.ps1` i `rozruszniki/instaluj.ps1` (instaluj.ps1 = blob 5f52c4e98ad806517c5608e90b32b358d78f47ba); potem `powershell -NoProfile -ExecutionPolicy Bypass -File rozruszniki\instaluj.ps1 -Maszyna ramie1 -OdciskDomu SHA256:32dP45eSMmVSt/G/CGvcxl/P+MO3Nwj9xeTh/GSA2wc` | blob zgodny (inny = STOP + meldunek); instalator puszcza tory przed kopią, kopiuje tylko przy komplecie (07.12 był STOP przy 50/52) | 508 s (09.12 15:45–15:54) |
| 6 | Meldunek | okno R1 | karta do `ramie1/do_domu/`: ostatnia linia instalatora `ZAINSTALOWANY: ramie1 · TORY: n/n` albo STOP z liniami ZLE; po pierwszym biegu z Harmonogramu linia `wersja=` z `TETNO.md` (TĘTNO raz na dobę, ok. 00:01) | n/n = liczba torów wersji | kilka minut |
| 7 | Zwrotka | ręka FLOW | pomiar `ramie1/do_domu/` + `TETNO.md` (data, wersja); zwrotka w `STAN.md` + linia DO_MATKI | — | minuty |

## Szablon bloku do kroku 4 (wzór z 09.12)
```
Tak, zgadzam się na wgranie rozrusznika. Pobierz FLOW (origin/eksperyment/przeplyw), weź rozruszniki/rozrusznik.ps1 z commita <sha>, sprawdź git hash-object = <blob> i zainstaluj tą samą drogą co 07.12 (worktree + instaluj.ps1 -Maszyna ramie1). Jeśli blob się nie zgadza, stań i nic nie instaluj. Wynik (TORY n/n, wersja) zapisz do ramie1/do_domu/ i podaj tutaj.
```
Pola: `<sha>` = commit FLOW z krokiem 3, `<blob>` = wynik `git hash-object` z kroku 3.

## Pułapka (dana od zl91, 09.12; granica zatwierdzona przez matkę 17:25)
- sha256 pliku z checkoutu LF różni się od sha256 na Windows (checkout CRLF): przykład ac2d53db — LF `4fea0d78…`, na R1 `9fc8cde4…` (to pokaże TETNO `wersja=`). W bloku zgody bramką jest BLOB (`git hash-object`), ten sam po obu stronach; sha256 podawać tylko z dopiskiem LF/CRLF.
- Granica procesu: kroki 1–6a' (kod, tory, blob, list ODNOW Pracowni) prowadzi zl91 w `kanon/ksiegi/PROCES_rozrusznik.md`; kroki 3–4 i 7 tego pliku (FLOW `rozruszniki/` i JEDEN blok wgrania na R1 dla twórcy) — ręka FLOW. Pułapka 5 zl91 („jeden blob w bloku, pośrednich nie instalować”) przyjęta.

## Czego nie wolno
- Instalować na R1 bez zdania twórcy wpisanego w oknie R1; ręka FLOW niczego na R1 nie instaluje ani nie zmienia (zmiany tam tylko po „tak” twórcy w oknie Ramienia).
- Zmieniać `KARTY` R1 (`ramie1/od_domu/KARTA.md`), `settings.json`, narzędzi.
- Force-push; kładzenia pliku z innym odciskiem niż podany.
- Pisać do KRONOS poza linią w `DO_MATKI.md` (dwa zawory).

## Most R1 — skąd startuje (zmierzone)
- Remote Control R1 startuje ze skrótu Autostartu użytkownika `Ramie1.lnk` (cel: `powershell.exe -NoExit -Command "claude remote-control --chrome"`), katalog roboczy `%USERPROFILE%\Desktop\PROBA`; Harmonogram zadań i klucze Run bez wpisów z claude/remote-control (źródło: FLOW `ramie1/do_domu/DIAGNOZA_0912_most.md`, commit 1ace2b3, odczyt 09.12 ok. 11:15).
- Przyczyna utraty okna 08.12: dwa restarty zainicjowane przez Windows Update (21:14:46 i 21:17:19) i ponowny start z Autostartu o 21:19; sposób logowania o 21:18 — nie ustalono (tamże).

## Nie zmierzone (nie zgaduję)
- Czasy kroków 1, 2 i 4.

## Źródła (nie ciąć, tylko odsyłać)
- KRONOS `kanon/pomiary/paczki_2311/ROZRUSZNIK_rece_pracowni_2811.md`: l.166 (meldunek), §24.19 pkt 4 (droga A i blok), l.1533 (droga pliku na R1: FLOW, nie ODNOW).
- FLOW `ramie1/INSTALACJA_rozrusznika_7ea4dc45.md` (kroki 1–3 i komenda instalatora); karty w `ramie1/do_domu/`: 20261207-1757 (STOP 50/52), 20261207-1956 (2f308cec, 52/52), 20261209-1555 (ac2d53db, 57/57).
- FLOW commity dowozu: 3017ae4 (2352e9b7), 8b822d3 (2a6d04997), d8afc66 (5c471fefb).
