zrodlo: Get-CimInstance Win32_Processor na maszynie RAMIE, okno Ramienia 1, 06.12.2026 ok. 23:29, tylko odczyt
cytat: Name: Intel(R) Core(TM) i5-8250U CPU @ 1.60GHz; NumberOfCores: 4; NumberOfLogicalProcessors: 8
twierdzenie: procesor Intel Core i5-8250U 1,60 GHz, 4 rdzenie, 8 wątków
liczba: 4 / 8
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: Get-CimInstance Win32_OperatingSystem, ta sama chwila
cytat: RAM_total_GB=7,7 RAM_free_GB=1,9
twierdzenie: RAM widoczny 7,7 GB, wolne 1,9 GB w chwili pomiaru
liczba: 7,7 GB / 1,9 GB
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: Get-CimInstance Win32_VideoController, ta sama chwila
cytat: Name: Intel(R) UHD Graphics 620; AdapterRAM: 1073741824; DriverVersion: 27.20.100.9664
twierdzenie: karta graficzna Intel UHD Graphics 620 (jedyna); AdapterRAM 1 GB; osobnej karty brak
liczba: 1 GB
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: Get-PhysicalDisk i Get-Volume, ta sama chwila
cytat: LITEON CA3-8D256 SSD NVMe 238 GB; C: 237,4 GB, wolne 171 GB
twierdzenie: jeden dysk SSD NVMe 238 GB (LITEON CA3-8D256), wolumin C: 171 GB wolne
liczba: 171 GB
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: Win32_OperatingSystem i HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion (DisplayVersion), ta sama chwila
cytat: OS=Microsoft Windows 11 Home | ver=10.0.26300 | build=26300; 26H2
twierdzenie: Windows 11 Home 26H2, kompilacja 26300
liczba: 26300
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: Get-Command ollama, rejestr Uninstall, Get-Process ollama*, ta sama chwila
cytat: ollama_cmd=C:\Users\…\AppData\Local\Programs\Ollama\ollama.exe; Ollama version 0.40.16; ollama_proc=2
twierdzenie: Ollama zainstalowana, wersja 0.40.16, 2 procesy ollama działały w chwili pomiaru
liczba: 0.40.16
status: ZE ŹRÓDŁA PIERWOTNEGO
nie znaleziono: pamięci dedykowanej GPU poza AdapterRAM (wartości qwMemorySize w rejestrze brak); listy modeli Ollama (nie sprawdzane).
