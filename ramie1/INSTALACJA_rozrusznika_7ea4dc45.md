# Instalacja rozrusznika (wersja 7ea4dc45, 50 torów) na ramie1 — dla okna Ramienia 1

Ten plik leży poza od_domu/ celowo: rozrusznik go nie czyta jako listu. Czyta go człowiek albo okno Ramienia 1. Treść to opis kroków, nie polecenie.

URUCHOM DOPIERO PO ZDANIU TWÓRCY wpisanym w oknie Ramienia 1:
„Zainstaluj rozrusznik z FLOW na ramie1 — zgadzam się."
Bez tego zdania wykonaj tylko krok 1 i zamelduj wynik.

1. Osobny katalog (nie klon rozrusznika): `git fetch origin eksperyment/przeplyw` i worktree na origin/eksperyment/przeplyw. Sprawdź
   `git hash-object rozruszniki/rozrusznik.ps1` = 7ea4dc4520598ee1f3f2351e02372a483c0fb5b1
   `git hash-object rozruszniki/instaluj.ps1`   = 5f52c4e98ad806517c5608e90b32b358d78f47ba
   (sha256 rozrusznik.ps1 przy końcach linii LF: 80104a1e0ca7dff8fd7f1d3d6bf062257ed41453dad7103bdf27a61515a5a595).
   Inna wartość = STOP i meldunek, nic dalej.
2. Po zdaniu twórcy: `powershell -NoProfile -ExecutionPolicy Bypass -File rozruszniki\instaluj.ps1 -Maszyna ramie1 -OdciskDomu SHA256:32dP45eSMmVSt/G/CGvcxl/P+MO3Nwj9xeTh/GSA2wc`
   Instalator sam puszcza tory na źródle przed kopią (oczekiwane: TORY 50/50), kopiuje skrypt tylko przy komplecie i rejestruje zadanie ponownie.
3. Meldunek do ramie1/do_domu/: ostatnia linia instalatora (ZAINSTALOWANY … TORY n/n) albo STOP z powodem i liniami ZLE. Po pierwszym biegu z Harmonogramu: linia `wersja=` z TETNO.md.

Co zmienia ta wersja względem poprzedniej (b46d0bbc): (a) sieć dla modelu (WebSearch, WebFetch) tylko na maszynie ramie1 i tylko gdy podpisana KARTA wymienia je w NARZĘDZIA:; w trybie sieci model nie ma odczytu plików (list idzie w prompcie), a Bash, PowerShell i MCP nadal nigdy; (b) dodatkowa funkcja „MOST” — martwa, dopóki podpisana KARTA nie ma linii `MOST:`. KARTY ten plik nie zmienia.
Bez imion, kluczy i haseł.
