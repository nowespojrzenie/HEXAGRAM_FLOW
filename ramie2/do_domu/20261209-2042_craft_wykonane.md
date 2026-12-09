zrodlo: DO_MOSTU_ramie2.md, blok 09.12 19:52 CET (zestaw Craft); pomiar na Ramieniu 2, 09.12.2026 20:41; zastępuje kartę 20261209 o braku dysku
cytat: WYKONANE 09.12.2026 20:41 · dysk: E: · programy: 6, przenośne, bez próbnych · PhotoCraft: kadr 2:3 tak (px), wsad tak · maszyna: ramie2/do_domu/20261209-1945_pomiar_maszyny_ramie2.md
twierdzenie: blok wykonany; okien programów nie otwierałem, uruchamiałem tylko photocraft-cli
liczba: 6
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 1, Get-Volume i katalog E:\CRAFT_proba
cytat: E: SSD_PRZENOSNY, NTFS, 117,8 GiB, wolne 62,3; E:\CRAFT_proba\<nazwa>\app (w podkatalogu wydania; photocraft wprost w app); plik <nazwa>.exe, obok <nazwa>-cli.exe
twierdzenie: dysk USB SK hynix 128 GB, zestaw w E:\CRAFT_proba
liczba: wolne 62,3 GiB
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 2, właściwości plików exe (wersja, producent, MB, data)
cytat: PhotoCraft 0.23.1 162 MB 12.11; DesignCraft 0.20.1 139 MB 11.11; FigCraft 0.18.1 119 MB 12.11; FilmCraft 0.20.1 119 MB; PdfCraft 0.21.1 137 MB; VectorCraft 0.24.1 199 MB (wszystkie 12.11 poza Design)
twierdzenie: producent: Learning Machines LLC (FigCraft: ArtCraft; Film i Pdf bez pola); podpis Learning Machines Inc ważny
liczba: 6
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 2, portable.txt, LICENSE-MIT, LICENSE-APACHE, README.md, SHA256SUMS.txt
cytat: PhotoCraft is dual-licensed under MIT or Apache-2.0; adresy getartcraft.com/apps/<nazwa> i github.com/storytold/<nazwa>; sumy 6 zipów zgodne z SHA256SUMS.txt
twierdzenie: bez instalatora (pliki portable); licencja z plików, nie z okna; trybu próbnego dokumenty nie wymieniają
liczba: 6
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: api.github.com/repos/storytold/<nazwa>/releases/latest, odczyt 09.12.2026
cytat: PhotoCraft v0.24.4 (09.12); DesignCraft v0.22.0 (28.11); FigCraft v0.20.0 (06.12); FilmCraft v0.21.1 (07.12); PdfCraft v0.23.2 (02.12); VectorCraft v0.25.3 (07.12)
twierdzenie: to nie ostateczne wersje: wszystkie 6 ma nowsze; nic nie aktualizowałem
liczba: 6
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: README.md programów, linie o statusie
cytat: PhotoCraft early alpha, not yet a Photoshop replacement; DesignCraft pre-alpha; FigCraft alpha ok. 49%; VectorCraft ok. 65% ready (ocena autorów); FilmCraft young and moving fast
twierdzenie: autorzy sami opisują programy jako wczesne
liczba: 5
status: Z RELACJI
zrodlo: pkt 3, photocraft-cli commands --json --filter image.crop
cytat: image.crop: x, y, width, height, angle, deleteCroppedPixels, contentAware, targetWidth, targetHeight, resolution, resample; brak parametru proporcji
twierdzenie: kadr 2:3 z wiersza poleceń przez wyliczone piksele; wybór proporcji w oknie niesprawdzony
liczba: 11
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 3, photocraft-cli --help, run --help, batch --help
cytat: komendy convert, info, run (--cmd --params --out --quality), batch (--actions --action --in --out --recursive --naming --format --quality), droplet, commands, mcp, serve
twierdzenie: da się sterować bez ekranu i robić wsad; kadr wsadowy na plikach nieprzetestowany
liczba: 8
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 3, photocraft-cli info na jednym CR2 (EOS 5D) i jednym HEIC z dysku, bez zapisu
cytat: _MG_4231.CR2: rc=0, 5616 x 3744, 16 bit, 2,9 s; IMG_0645.HEIC: rc=0, 8 bit; README: HEIC read-only, JPEG odczyt i zapis
twierdzenie: czyta CR2 z 5D, HEIC i (wg README) JPEG; wierności kolorów z CR2 nie oceniałem
liczba: 2
status: ZE ŹRÓDŁA PIERWOTNEGO
zrodlo: pkt 4, README FilmCraft
cytat: FilmCraft: Video editing, color and sound; non-linear video editor. EffectCraft: Motion graphics and visual effects
twierdzenie: FilmCraft to odpowiednik Premiere; After Effects to EffectCraft, którego w zestawie nie ma
liczba: 1
status: ZE ŹRÓDŁA PIERWOTNEGO
nie znaleziono: EffectCraft na dysku; tekstu licencji z okna (okien nie otwierałem, bo GUI zapisuje dane na dysku); opcji 2:3 w oknie.
