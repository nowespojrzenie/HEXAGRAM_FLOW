zrodlo: VBoxManage na Ramieniu 2 i SHA256SUMS z virtualbox.org, 25.12.2026
cytat: 7.2.24r175303; instalator kod 0; suma instalatora zgodna z SHA256SUMS
twierdzenie: WYKONANE 20:10 CET: VirtualBox zaktualizowany z 6.1.32 do 7.2.24, sha256 zgodna tak
liczba: 7.2.24
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: SHA256SUMS z releases.ubuntu.com/24.04 i suma pobranego pliku
cytat: ubuntu-24.04.5-live-server-amd64.iso, suma zgodna
twierdzenie: Obraz Ubuntu Server 24.04.5 pobrany do Pobranych, sha256 zgodna tak
liczba: 24.04.5
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: ekran maszyny i VBoxManage showvminfo, 25.12.2026
cytat: Ubuntu 24.04.5 LTS tty1, ekran logowania; po wyłączeniu poweroff, memory=1024
twierdzenie: Maszyna zl82-obcy założona tak, Ubuntu zainstalowane tak, teraz wyłączona z 1024 MB i pustym napędem
liczba: 1 vCPU, 1024 MB, dysk 20 GB, 1 karta NAT
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pomiar wolnej pamięci gospodarza co około 5 s w trakcie instalacji
cytat: przed startem 3585 MB, najmniej w trakcie 1532 MB
twierdzenie: Wolna pamięć gospodarza nie spadła poniżej progu 512 MB, przeglądarka i Ollama były zamknięte
liczba: przed 3585 MB, najmniej 1532 MB, C: wolne po 48,6 GB
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: rozmowa w oknie mostu Ramienia 2, 25.12.2026
cytat: twórca napisał w trakcie instalacji: Prowadź
twierdzenie: Ekrany instalatora klikał most na słowo twórcy; konto i hasło wpisał twórca sam
liczba: odstępstwo od punktu 4 bloku
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: ekrany instalatora Ubuntu widziane przez most
cytat: Zainstaluj serwer SSH bez zaznaczenia; lista snapów bez zaznaczeń
twierdzenie: Serwera OpenSSH i dodatkowych pakietów nie wybrano; instalator pobrał poprawki bezpieczeństwa
liczba: 0 dodatkowych pakietów wybranych
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: VBoxManage list vms i porównanie sum kopii, 25.12.2026
cytat: MINT nadal na liście; kopia w C:\KOPIA_MINT_2512, 0 niezgodności
twierdzenie: Zastana maszyna MINT nie była uruchamiana ani zmieniana przez most, jej kopia leży poza VirtualBoxem
liczba: 8,93 GB kopii
status: ZE ŹRÓDŁA PIERWOTNEGO
nie znaleziono: sprawdzenia od wewnątrz, czy w zainstalowanym systemie nie działa serwer SSH; most się nie logował
