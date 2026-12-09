zrodlo: Get-CimInstance Win32_Processor i Win32_ComputerSystem na maszynie RAMIE, okno Ramienia 2, 09.12.2026 ok. 19:40, tylko odczyt
cytat: Intel(R) Core(TM) i7-2620M CPU @ 2.70GHz; NumberOfCores: 2; NumberOfLogicalProcessors: 4; Dell Latitude E6520
twierdzenie: laptop Dell Latitude E6520, procesor Intel Core i7-2620M 2,70 GHz, 2 rdzenie, 4 wątki
liczba: 2 / 4
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: Win32_OperatingSystem, Win32_PhysicalMemory, Win32_PhysicalMemoryArray, ta sama chwila
cytat: RAM całkowity 7,88 GiB, wolny 0,85 GiB; 2 x 4 GB 1600 MHz; sloty 2, maks. 16 GB
twierdzenie: RAM 8 GB (2x4 GB, oba sloty zajęte), widoczne 7,88 GiB, wolne 0,85 GiB w chwili pomiaru; płyta maks. 16 GB
liczba: 7,88 GiB / 0,85 GiB
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: Win32_VideoController i polecenie nvidia-smi, ta sama chwila
cytat: Intel(R) HD Graphics 3000; AdapterRAM 2108 MB; sterownik 9.17.10.4459; nvidia-smi: brak
twierdzenie: jedna karta graficzna Intel HD Graphics 3000 (zintegrowana), AdapterRAM 2108 MB; nvidia-smi brak
liczba: 2108 MB
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: Get-PhysicalDisk, Win32_LogicalDisk, Get-Volume, ta sama chwila
cytat: SAMSUNG SSD PM830 256GB, SSD, SATA, 238 GB; C: 237,9 GiB NTFS Healthy, wolne 73,8 GiB
twierdzenie: jeden dysk SSD SATA Samsung PM830 256 GB, wolumin C: 73,8 GiB wolne
liczba: 73,8 GiB
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: Win32_OperatingSystem i HKLM CurrentVersion (DisplayVersion, UBR), ta sama chwila
cytat: Microsoft Windows 10 Pro 10.0.19045, 64-bit; 22H2; 19045.6466
twierdzenie: Windows 10 Pro 22H2, kompilacja 19045.6466, 64-bit
liczba: 19045.6466
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: Get-Command ollama, ollama --version, ollama list, Get-Process ollama*, ta sama chwila
cytat: ollama version is 0.40.21; phi4-mini:latest 2.5 GB; gemma3:1b 806 MB; procesy: ollama 23 MB, ollama app 59 MB
twierdzenie: Ollama 0.40.21 zainstalowana, 2 procesy, modele lokalne: phi4-mini 2,5 GB i gemma3:1b 806 MB
liczba: 0.40.21
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: DO_MOSTU_ramie2.md, blok 07.12 00:57 CET (pomiar maszyny)
cytat: WYKONANE 09.12.2026 19:45 · ramie2/do_domu/20261209-1945_pomiar_maszyny_ramie2.md
twierdzenie: blok 07.12 00:57 wykonany jako pomiar tylko do odczytu; nic nie zainstalowano, PATH bez zmian
liczba: 1
status: ZE ŹRÓDŁA PIERWOTNEGO
nie znaleziono: pamięci dedykowanej GPU poza AdapterRAM (nie sprawdzano rejestru); pomiaru wydajności (benchmarku) nie robiono.
