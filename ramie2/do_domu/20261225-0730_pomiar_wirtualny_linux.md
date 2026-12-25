zrodlo: pkt 1, Win32_Processor i systeminfo
cytat: Intel Core i7-2620M 2.70GHz; rdzenie 2; wątki 4; wirtualizacja w oprogramowaniu układowym: włączona; SLAT: tak
twierdzenie: procesor i stan wirtualizacji sprzętowej
liczba: 4
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 2, Win32_OperatingSystem
cytat: RAM 7,88 GB; wolny w chwili pomiaru 1,80 GB
twierdzenie: pamięć całkowita i wolna
liczba: 7,88
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 3, Win32_LogicalDisk
cytat: C: wolne 64,3 GB z 237,9 GB; innych dysków wewnętrznych: 0
twierdzenie: wolne miejsce na dysku systemowym
liczba: 64,3
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 4, Win32_OperatingSystem i rejestr
cytat: Windows 10 Pro 22H2; kompilacja 19045
twierdzenie: wydanie i wersja Windows
liczba: 19045
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 5, wsl --status, usługi vmms i vmcompute, VBoxManage --version
cytat: WSL2: wsl --status rc=50, brak; Hyper-V: usług vmms i vmcompute brak, hiperwizor nie działa, stanu funkcji nie odczytano bez podniesienia uprawnień; VirtualBox: 6.1.32r149290, jest
twierdzenie: obecność WSL2, Hyper-V i VirtualBox
liczba: 1 z 3
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 6, Get-LocalUser i grupa Administratorzy
cytat: kont lokalnych 5; w grupie administratorów 2, z czego 1 włączone
twierdzenie: liczba kont i kont administratorów
liczba: 5
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 7, Get-NetAdapter i Get-NetNeighbor
cytat: aktywne łącze: Wi-Fi; kabel: brak; karta VirtualBox Host-Only jest; wpisów sąsiadów w sieci: 1; Eksploratora Sieć nie otwierano
twierdzenie: rodzaj łącza i widoczność innych urządzeń
liczba: 1
status: Z RELACJI
zrodlo: wykonanie bloku 18.12 14:4x
cytat: WYKONANE 25.12 07:30 · CPU i7-2620M 2/4 · wirtualizacja tak · RAM 1,8/7,88 GB · dysk C: wolne 64,3 GB · Windows 10 Pro 22H2 · WSL2 brak/Hyper-V brak/VirtualBox 6.1.32 · konta 5 (admin 2) · sieć Wi-Fi, inne urządzenia widoczne: nie ustalono
twierdzenie: linia wyniku z bloku
liczba: 1
status: ZE ŹRÓDŁA PIERWOTNEGO
nie znaleziono: listy innych urządzeń w sieci domowej z Eksploratora.
