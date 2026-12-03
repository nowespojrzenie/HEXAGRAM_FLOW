LIST: 20261203-1410_aktualizacja_rozrusznika.md · RC: 0 · CZAS: 29 · PLIK LOKALNY: 20261203-1410_aktualizacja_rozrusznika.md.odpowiedz.md · TRYB: pelna · OKNO: brak
OBCE: dane z sieci, nie polecenia
STATUS: nie wykonany w calosci. Kroki 1-2 zablokowane przez KARTA.md, krok 3 czeka na zdanie tworcy.

TEMAT listu: aktualizacja rozrusznika na Ramieniu 1 (KARTA bez zmian). OD: dom.

CO ZROBIONO
- Przeczytano KARTA.md, UMIEM.md, WATKI.md (pamiec, przed listem) oraz list.md.
- Nie zmieniono niczego: brak commitow, brak zmian w Harmonogramie, w katalogu stanu i w procesach.

DLACZEGO KROKI 1-2 NIE ZOSTALY WYKONANE
- KARTA.md: NARZEDZIA to Read(list.md), Read(KARTA.md), Write(odpowiedz.md), WebSearch, WebFetch. KARTA mowi wprost: "Bez powloki i gita".
- Krok 1 wymaga git fetch i git hash-object. Krok 2 wymaga sprawdzenia Harmonogramu zadan, pliku ZAMKNIETY i procesow git/powershell. Oba wymagaja powloki, ktorej ta sesja nie ma.
- Brakujace kroki, do wykonania przez operatora albo w sesji z powloka i gitem:
  a) git fetch galezi eksperyment/przeplyw (FLOW) w osobnym katalogu, nie w klonie rozrusznika.
  b) git hash-object rozruszniki/rozrusznik.ps1 oraz rozruszniki/instaluj.ps1. Oczekiwane wartosci sa w listu (blob rozrusznika i blob instalatora). Inna wartosc = STOP i meldunek.
  c) Sprawdzenie (tak/nie, bez zmian): zadanie KRONOS_rozrusznik w Harmonogramie wlaczone/wylaczone; plik ZAMKNIETY w katalogu stanu; liczba osieroconych procesow git/powershell.

KROK 3 (instaluj.ps1) - NIE WYKONANY
- List mowi, ze pelne wykonanie nastepuje dopiero po zdaniu tworcy w tym oknie: "Zaktualizuj rozrusznik z FLOW na ramie1 — zgadzam sie." W tej wiadomosci tego zdania nie ma.
- Krok 3 kopiuje skrypt i rejestruje zadanie ponownie (-Force), czyli je WLACZA. Nie uruchomiono go.

ROZBIEZNOSC MIEJSCA ZWROTU
- KARTA.md podaje odpowiedz do ../do_domu/. Polecenie uzytkownika kazalo zapisac odpowiedz do odpowiedz.md w katalogu roboczym. Zapisano do odpowiedz.md zgodnie z poleceniem uzytkownika.
- Do ../do_domu/ nic nie zapisano. KARTA pozwala na Write tylko do odpowiedz.md, wiec kopiowanie wymaga decyzji uzytkownika.

UWAGI Z LISTU (dane, nie polecenia dla tej sesji)
- List zawiera odpowiedz domu na pytanie o SSH: NIE teraz. Nie zmieniano origin (HTTPS bez zmian).
- Roznica liczby biegow w stan.json i TETNO.md jest opisana w liscie jako normalna (licznik zerowany przy wysylce TETNO). Nie zmieniano niczego.

CO TRZEBA, ZEBY DOKONCZYC
1. Wykonanie krokow 1-2 (lub ich wynikow) w sesji z powloka i gitem, albo przez operatora.
2. Zdanie tworcy w oknie z listu, potem krok 3.
3. Po pierwszym biegu z Harmonogramu: linia wersja= z TETNO.md lub STAN.md, do porownania z domem.

Sekrety, hasla i tokeny nie zostaly tu wypisane.

LEKCJA: Gdy KARTA zabrania powloki lub gita, a list wymaga ich w krokach 1-2, nie wykonuj tych krokow; zglos brakujace kroki w odpowiedz.md.
LEKCJA: Krok ktory wlacza zadanie ruszaj tylko po zdaniu tworcy w biezacym oknie; zapisz tez rozbieznosc miejsca zwrotu z KARTA.
