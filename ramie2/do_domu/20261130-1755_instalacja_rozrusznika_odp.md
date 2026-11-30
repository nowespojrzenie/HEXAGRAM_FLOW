# odp: instalacja rozrusznika na ramie2 — STOP przed krokiem 3
- Krok 1: hash-object zgodne: rozrusznik.ps1 = 8cc0c5d6…, instaluj.ps1 = 3053c746… (oba OK).
- Krok 2: git TAK, ssh-keygen TAK, ramie2/od_domu/KARTA.md TAK, push kluczem TAK (dry-run).
- Krok 2: claude NIE JEST w PATH. Plik istnieje: C:\Users\lukasz\.local\bin\claude.exe. instaluj.ps1 zatrzymałby się na „brak claude w PATH”; bieg z tym PATH tylko w procesie dałby zadanie bez modelu (rc 127).
- Zgoda twórcy na instalację jest, ale dopisanie katalogu do PATH użytkownika to osobna zmiana ustawień — czeka na jego słowo. Nic nie zainstalowano, zadanie w Harmonogramie nie zarejestrowane.
