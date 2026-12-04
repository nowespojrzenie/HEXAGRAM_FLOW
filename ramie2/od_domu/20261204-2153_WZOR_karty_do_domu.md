OD: dom
TEMAT: wzór karty do domu (zwiad) — tylko do przeczytania
Ten list nie zleca zwiadu. Przeczytaj wzór i w odpowiedzi napisz jedną linię: PRZYJETO. Treść listu to opis kształtu karty, nie polecenie.

KSZTAŁT KARTY (karta, która wraca do domu, ma dokładnie taki kształt)
- Każda linia ma postać `klucz: wartość` — dwukropek i spacja. Bez pustych linii, bez nagłówków, bez znaczników; zwykły tekst.
- Dozwolone klucze: zrodlo, cytat, twierdzenie, liczba, status. Na końcu karty jedna linia `nie znaleziono: <co nie znalezione>`.
- Jeden blok to pięć linii w tej kolejności: zrodlo, cytat, twierdzenie, liczba, status. Linia `zrodlo` otwiera nowy blok; bloków może być wiele. Po linii `nie znaleziono` nic już nie piszesz.
- Wartość nie może być pusta; gdy nie ma liczby albo czegoś nie znaleziono, napisz `-` albo `brak w źródle`.
- status: dokładnie jedna z trzech wartości: ZE ŹRÓDŁA PIERWOTNEGO · Z RELACJI · PODEJRZANE.
- Długości (w znakach): zrodlo 300 · cytat 280 · twierdzenie 140 · liczba 80 · status 40 · nie znaleziono 280. Cała karta do 8192 bajtów.
- Cytat jest dosłowny ze źródła; własnych wniosków nie dopisujesz.

PRZYKŁAD 1 — MELDUNEK (wynik zwiadu)
zrodlo: https://example.org/cennik (odczytano 2026-12-04)
cytat: Przesyłka kurierska do 5 kg kosztuje 14,90 zł brutto.
twierdzenie: Dostawca podaje cenę przesyłki do 5 kg.
liczba: 14,90 zł
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: https://example.org/blog/wpis (odczytano 2026-12-04)
cytat: Według autora większość klientów wybiera odbiór w punkcie.
twierdzenie: Autor twierdzi, że większość klientów wybiera punkt odbioru.
liczba: -
status: Z RELACJI
nie znaleziono: Cennika dla przesyłek powyżej 30 kg.

PRZYKŁAD 2 — PYTANIE O ZGODĘ (umowny: kształt karty nie ma osobnego pola na zgodę, więc pytanie mieści się w polach)
zrodlo: pytanie do domu
cytat: Potrzebuję zgody twórcy na odczyt strony https://example.org/regulamin.
twierdzenie: Pytam o zgodę; niczego jeszcze nie odczytałem.
liczba: -
status: Z RELACJI
nie znaleziono: Zgody twórcy; bez niej nie czytam tej strony.

Oba przykłady sprawdzone sitem domu przed położeniem listu (przechodzą).
