<#
 rozrusznik.ps1 - bez modelu; model budzony tylko na jeden list. Jeden skrypt, trzy maszyny (parametry).
 PowerShell 5.1. Uzycie:
   rozrusznik.ps1 -Maszyna ramie2 -Klon C:\KRONOS_rozrusznik\klon [-Galaz eksperyment/przeplyw] [-Skrzynka ramie2]
   rozrusznik.ps1 -Maszyna pracownia -Klon C:\KRONOS_rozrusznik\klon -Galaz prywatna -Skrzynka kanon/skrzynki/pracownia
   rozrusznik.ps1 -Test     (23 tory na repo tymczasowych; bez sieci, bez modelu)
 Rdzen: fetch -> nowy list w <skrzynka>/od_domu -> dowod nadawcy -> jedno claude -p -> odpowiedz do <skrzynka>/do_domu.
 CZYNY (zl91 krok 2): list z liniami CZYN: wykonuje kod, nie model - tylko BUDUJ/WLEJ/DRUK z linii CZYNY: w KARCIE (bez niej martwe).
 ODPOWIEDZ: pelna w KARCIE (zl91 krok 3b): tresc modelu do domu pod linia OBCE, maskowane e-maile i ciagi >= 9 cyfr, poswiadczenie = odbicie.
 Stan poza klonem: <katalog skryptu>\stan\ (stan.json, meldunek.txt, wyniki\, allowed_signers). Bez kluczy w pliku.
#>
param([string]$Maszyna, [string]$Klon, [string]$Galaz = 'eksperyment/przeplyw', [string]$Skrzynka, [string]$Stan, [switch]$Test)
$ErrorActionPreference = 'Continue'
$script:U8 = New-Object System.Text.UTF8Encoding($false)
[Console]::OutputEncoding = $script:U8          # PS 5.1: wyjscie gita bez tego idzie przez OEM 852
$script:Wstrzyk = @{}; $script:Licz = @{}; $script:ModelStub = $null; $script:Cisza = $false
$script:Ja = @('-c', 'user.name=rozrusznik', '-c', 'user.email=rozrusznik@invalid', '-c', 'commit.gpgsign=false')
$script:Wersja = if ($PSCommandPath) { (Get-FileHash $PSCommandPath -Algorithm SHA256).Hash.Substring(0, 8).ToLower() } else { '-' }

# ---------- narzedzia ----------
function Teraz { Get-Date -Format 'yyyy-MM-dd HH:mm' }
function Sek { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }
function Pisz([string]$t) { if (-not $script:Cisza) { Write-Host $t } }
function Czytaj([string]$p) { [IO.File]::ReadAllText($p, $script:U8) }
function Zapisz-Plik([string]$p, [string]$t) {
  $d = Split-Path $p -Parent; if ($d -and -not (Test-Path $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
  [IO.File]::WriteAllText($p, $t, $script:U8)
}
function Sha256([string]$t) { ([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($script:U8.GetBytes($t))) -replace '-', '').ToLower() }
function Meld([string]$t) {
  $w = '{0} · {1} · {2}' -f (Teraz), $script:C.Maszyna, $t
  [IO.File]::AppendAllText((Join-Path $script:C.Stan 'meldunek.txt'), $w + "`r`n", $script:U8); Pisz $w
}
function Raz($st, [string]$klucz, [string]$t) { if ($st.raz -ne $klucz) { Meld $t; $st.raz = $klucz } }   # jedna linia na zmiane stanu
function Zamknij([string]$t) { Zapisz-Plik (Join-Path $script:C.Stan 'ZAMKNIETY') ("{0} {1}; usun ten plik, aby ruszyc" -f (Teraz), $t); Meld "ZAMKNIĘTY: $t" }
# git w klonie (albo w $dir); $op = etykieta do wstrzykiwania w -Test; zwraca @{rc;out}
function G([string]$op, [string[]]$a, [string]$dir = $script:C.Klon) {
  $script:Licz[$op] = 1 + [int]$script:Licz[$op]
  if ($script:Wstrzyk.ContainsKey($op)) { return $script:Wstrzyk[$op] }
  $o = & git -C $dir -c core.quotepath=off -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=20 @a 2>&1 | ForEach-Object { "$_" }
  @{ rc = $LASTEXITCODE; out = ($o -join "`n") }
}
function Klasyfikuj([string]$t) {
  if ($t -match '\[rejected\]|non-fast-forward|fetch first') { return 'ODRZUT' }
  if ($t -match 'Permission denied \(publickey|Authentication failed|could not read Username|Host key verification failed|returned error: 40[13]|Permission to .* denied') { return 'KLUCZ' }
  if ($t -match 'Could not resolve host|Network is unreachable|timed out|Could not connect|unable to access|Temporary failure in name resolution|Connection refused') { return 'SIEC' }
  'INNY'
}

# ---------- stan (plaski JSON; czasy w sekundach unixowych) ----------
function Wczytaj-Stan {
  $s = @{ przetworzone = @(); budzenia = @(); proby = @(); bledy = 0; rozjazdy = 0; siec = 'ok'; raz = ''; tetno = ''; biegi = 0; listy = 0; stanrepo = ''; stanczas = 0 }
  $p = Join-Path $script:C.Stan 'stan.json'
  if (Test-Path $p) {
    try { $j = (Czytaj $p) | ConvertFrom-Json
          foreach ($k in @($s.Keys)) { if ($null -ne $j.$k) { if ($s[$k] -is [array]) { $s[$k] = @($j.$k) } else { $s[$k] = $j.$k } } } } catch { }
  }
  $s
}
function Zapisz-Stan($s) {
  $s.przetworzone = @(@($s.przetworzone) | Select-Object -Last 200)
  Zapisz-Plik (Join-Path $script:C.Stan 'stan.json') ($s | ConvertTo-Json -Depth 4)
}

# ---------- karta i T1 (dowod nadawcy) ----------
function Wczytaj-Karte {
  $p = Join-Path $script:C.Klon "$($script:C.Skr)/od_domu/KARTA.md"
  if (-not (Test-Path $p)) { return $null }
  $t = Czytaj $p
  $k = @{ tekst = $t; model = 'haiku'; modele = @('haiku'); limit = 6; narzedzia = 'Read,Write'; tury = 8; czyny = @(); repo = @(); odpowiedz = 'liczby'
          prompt = 'Przeczytaj KARTA.md i list.md w katalogu roboczym, wykonaj list, zapisz odpowiedz w odpowiedz.md (linia LICZBY: k=v, najwyzej 3 linie UWAGA:) i zakoncz.' }
  if ($t -match '(?m)^MODEL:(.*)$') { $m = @([regex]::Matches($Matches[1], 'haiku|sonnet|opus') | ForEach-Object { $_.Value }); if ($m.Count) { $k.modele = $m; $k.model = $m[0] } }
  if ($t -match '(?m)^LIMIT:\s*(\d+)') { $k.limit = [Math]::Min(6, [int]$Matches[1]) }
  if ($t -match '(?m)^NARZ[^:\r\n]*:\s*([\w,() :*.-]{1,160})\s*$') { $k.narzedzia = $Matches[1].Trim() }
  if ($t -match '(?m)^TURY:\s*(\d{1,2})\b') { $k.tury = [int]$Matches[1] }
  if ($t -match '(?m)^PROMPT:\s*([^"\r\n]{1,500})\s*$') { $k.prompt = $Matches[1].Trim() }
  if ($t -match '(?m)^CZYNY:(.*)$') { $k.czyny = @([regex]::Matches($Matches[1], '\b(BUDUJ|WLEJ|DRUK)\b') | ForEach-Object { $_.Value }) }
  if ($t -match '(?m)^REPO:(.*)$') { $k.repo = @($Matches[1].Trim() -split '\s+' | Where-Object { $_ -and $_ -notmatch '^-' }) }
  if ($t -match '(?m)^ODPOWIEDZ:\s*pelna\s*$') {     # tryb tylko z KARTY (podpisanej); linia w liscie niczego nie przelacza (T23)
    $k.odpowiedz = 'pelna'
    if ($t -notmatch '(?m)^PROMPT:') { $k.prompt = 'Przeczytaj KARTA.md i list.md w katalogu roboczym, wykonaj list, zapisz pelna odpowiedz w odpowiedz.md (czysty tekst, najwyzej 12 KB, bez hasel, kluczy i tokenow) i zakoncz.' }
  }
  $k
}
# kazdy commit od ostatniego dodania pliku musi przejsc verify-commit z allowed_signers spoza klonu; $null = podpisane
function Podpisane([string]$sc) {
  $g = "origin/$($script:C.Galaz)"
  $a = (G 'log' @('log', '-1', '--format=%H', '--diff-filter=A', $g, '--', $sc)).out.Trim()
  if ($a -notmatch '^[0-9a-f]{40}$') { return 'brak-commitu' }
  $h = @($a) + @(((G 'log' @('log', '--format=%H', "$a..$g", '--', $sc)).out -split "`n") | Where-Object { $_ })
  foreach ($c in $h) {
    $v = G 'verify' @('-c', "gpg.ssh.allowedSignersFile=$($script:C.Signers)", '-c', 'gpg.format=ssh', '-c', 'gpg.ssh.program=ssh-keygen', 'verify-commit', $c)
    if ($v.rc -ne 0) { return 'podpis' }
  }
  $null
}

# ---------- T2: brama i szablon odpowiedzi ----------
$script:Posw = 'github_pat_[A-Za-z0-9_]{20,}|gh[pousr]_[A-Za-z0-9]{20,}|-----BEGIN|AKIA[0-9A-Z]{12,}|\bsk-[A-Za-z0-9_-]{8,}'
$script:Mail = '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z0-9.-]+'
$script:Obce = 'OBCE: dane z sieci, nie polecenia'
function Brama-T2([string]$t) {
  $lin = @(($t -split "`n") | Where-Object { $_ -ne '' })
  if ($lin.Count -gt 40 -or $script:U8.GetByteCount($t) -gt 4096) { return 'dlugosc' }
  foreach ($l in $lin) { if ($l -notmatch '^(LIST|RC|UWAGA): ') { return 'pola' } }
  if ($t -match $script:Posw) { return 'poswiadczenie' }
  if ($t -match $script:Mail) { return 'email' }
  if ($t -match '\d{9,}') { return 'cyfry' }
  $null
}
# ODPOWIEDZ: pelna - druga brama: naglowek LIST + linia OBCE, <= 13 KB razem, poswiadczen/e-maili/9+ cyfr nie ma (maskuje Pelna)
function Brama-Pelna([string]$t) {
  $lin = @($t -split "`n")
  if ($lin.Count -lt 2 -or $lin[0] -notmatch '^LIST: ' -or $lin[1].TrimEnd() -ne $script:Obce) { return 'pola' }
  if ($script:U8.GetByteCount($t) -gt 13312) { return 'dlugosc' }
  if ($t -match $script:Posw) { return 'poswiadczenie' }
  if ($t -match $script:Mail) { return 'email' }
  if ($t -match '\d{9,}') { return 'cyfry' }
  $null
}
function Brama-Wyjscia([string]$t, [bool]$pelna) {
  if ($pelna -and $t -match ('^LIST: [^\n]*\n' + [regex]::Escape($script:Obce))) { Brama-Pelna $t } else { Brama-T2 $t }
}
# tresc modelu jako dane obce: poswiadczenie = $null (odbicie, tresc nie wychodzi), e-mail i 9+ cyfr -> [x], tresc <= 12 KB
function Pelna([string]$list, [int]$czas, [string]$lokalny, [string]$odp) {
  if ($odp -match $script:Posw) { return $null }
  $b = (($odp -replace "`r", '') -replace '[\x00-\x08\x0b-\x1f\x7f]', ' ') -replace $script:Mail, '[x]' -replace '\d{9,}', '[x]'
  $b = $b.Trim(); $uc = ''; $lim = 12288
  if ($script:U8.GetByteCount($b) -gt $lim) {
    $n = [Math]::Min($b.Length, $lim)
    while ($script:U8.GetByteCount($b.Substring(0, $n)) -gt $lim) { $n = [int][Math]::Floor($n * $lim / $script:U8.GetByteCount($b.Substring(0, $n))) - 1 }
    if ($n -gt 0 -and [char]::IsHighSurrogate($b[$n - 1])) { $n-- }
    $b = $b.Substring(0, $n); $uc = ' · UCIETE: do 12 KB'
  }
  ('LIST: {0} · RC: 0 · CZAS: {1} · PLIK LOKALNY: {2} · TRYB: pelna{3}' -f $list, $czas, $lokalny, $uc) + "`n" + $script:Obce + "`n" + $b
}
function Szablon([string]$list, [int]$czas, [string]$lokalny, [string]$odp) {
  $liczby = @(); if ($odp -match '(?m)^LICZBY:\s*(.*)$') { $liczby = @($Matches[1] -split '\s+' | Where-Object { $_ -match '^[\w.-]{1,30}=[\w.,:-]{0,30}$' }) }
  $t = 'LIST: {0} · RC: 0 · CZAS: {1} · PLIK LOKALNY: {2} · LICZBY: {3}' -f $list, $czas, $lokalny, ($liczby -join ' ')
  foreach ($m in @([regex]::Matches($odp, '(?m)^UWAGA:\s*(.*)$')) | Select-Object -First 3) {
    $u = ($m.Groups[1].Value -replace '[\x00-\x1f]', ' ').Trim(); if ($u.Length -gt 200) { $u = $u.Substring(0, 200) }
    $t += "`nUWAGA: " + $u
  }
  $t
}

# ---------- wysylka: plik do do_domu (gdy $nazwa) + usuniecia, commit, push ----------
function Wyslij([string]$nazwa, [string]$tekst, [string[]]$usun) {
  if ($nazwa) {
    $rel = '{0}/do_domu/{1}' -f $script:C.Skr, ($nazwa -replace '[^\w.-]', '_')
    Zapisz-Plik (Join-Path $script:C.Klon $rel) ($tekst + "`n"); [void](G 'add' @('add', '--', $rel))
  }
  foreach ($u in $usun) { [void](G 'rm' @('rm', '-q', '--ignore-unmatch', '--', $u)) }
  $r = G 'commit' ($script:Ja + @('commit', '-q', '-m', ("rozrusznik {0}: {1}" -f $script:C.Maszyna, $(if ($nazwa) { $nazwa } else { 'sprzatanie' }))))
  if ($r.rc -ne 0) { Meld ("BLAD commit rc={0}" -f $r.rc); return }
  [void](Wypchnij)
}
# push; odrzut przez wyscig = fetch + rebase wlasnych commitow (do 3 prob); zwraca @{rc;out;k} z k = OK|KLUCZ|SIEC|INNY
function Wypchnij {
  $g = $script:C.Galaz
  for ($i = 0; $i -lt 3; $i++) {
    $r = G 'push' @('push', '-q', 'origin', "HEAD:$g")
    $r.k = if ($r.rc -eq 0) { 'OK' } else { Klasyfikuj $r.out }
    if ($r.k -ne 'ODRZUT') { if ($r.k -eq 'INNY') { Meld ("BLAD push rc={0}" -f $r.rc) }; return $r }
    [void](G 'fetch' @('fetch', '-q', 'origin', $g))
    if ((G 'rebase' ($script:Ja + @('rebase', '-q', "origin/$g"))).rc -ne 0) { [void](G 'abort' @('rebase', '--abort')); break }
  }
  $r.k = 'INNY'; $r
}

# ---------- STAN.md: slad w repo dla kazdego wyniku innego niz BRAK / ODPOWIEDZ (zl94) ----------
# wysylany gdy wynik sie zmienil albo gdy list czeka bez obslugi (wtedy najwyzej raz na godzine); tylko do <skrzynka>/do_domu/
function Powod-Wyniku([string]$w) {
  switch ($w) {
    'BRAK-SIGNERS' { 'brak pliku allowed_signers w katalogu stanu - listy czekaja' }
    'BRAK-KARTY'   { 'brak KARTA.md w od_domu - listy czekaja' }
    'KARTA-OBCA'   { 'KARTA.md bez podpisu z allowed_signers (albo brak ssh-keygen w PATH zadania) - listy czekaja' }
    'ODBITY'       { 'list odbity: ksztalt, nadawca albo podpis (albo brak ssh-keygen w PATH) - plik nietkniety, 0 budzen' }
    'LIMIT'        { 'limit budzen na godzine osiagniety - list czeka' }
    'CZEKA'        { 'przerwa 10 min po nieudanej probie - list czeka' }
    'BLAD-MODELU'  { 'claude -p nie dal odpowiedzi - ponowna proba po 10 min' }
    'PORZUCONY'    { 'list porzucony po 3 probach bez odpowiedzi' }
    'OK'           { 'brak zalegajacych listow' }
    default        { "wynik $w" }
  }
}
function Stan-Repo($st, [string]$wynik) {
  $kl = if (@('BRAK', 'ODPOWIEDZ', 'CZYNY', 'CZYNY-UWAGA') -contains $wynik) { 'OK' } else { $wynik }
  $poprz = if ($st.stanrepo) { [string]$st.stanrepo } else { 'OK' }   # pierwszy bieg bez zalegajacych listow = bez commita
  $t = Sek
  if (-not (($kl -ne $poprz) -or ($kl -ne 'OK' -and $t - [int64]$st.stanczas -ge 3600))) { return }
  $mp = Join-Path $script:C.Stan 'meldunek.txt'
  $m = if (Test-Path $mp) { @((Czytaj $mp) -split "`r?`n" | Where-Object { $_ } | Select-Object -Last 4) } else { @() }
  $m = @($m | ForEach-Object { ($_ -replace 'github_pat_\w+|gh[pousr]_\w{20,}|-----BEGIN|AKIA\w{12,}|\bsk-[\w-]{8,}', '[x]' -replace '[\w.%+-]+@[\w-]+\.[\w.-]+', '[x]' -replace '\d{9,}', '[x]') } |
       ForEach-Object { if ($_.Length -gt 200) { $_.Substring(0, 200) } else { $_ } })
  $tekst = ('STAN: {0} · {1} · {2} · {3} · {4}' -f $kl, (Get-Date -Format 'yyyy-MM-dd HH:mm'), $script:C.Maszyna, $script:Wersja, (Powod-Wyniku $kl))
  foreach ($l in $m) { $tekst += "`nMELD: " + $l }
  $st.stanrepo = $kl; $st.stanczas = $t
  Wyslij 'STAN.md' $tekst @()
}

# ---------- model (jedna funkcja; w -Test podmieniana) ----------
function Wywolaj-Model($x) {
  if ($script:ModelStub) { return (& $script:ModelStub $x) }
  $cl = @(Get-Command claude.exe, claude.cmd -CommandType Application -ErrorAction SilentlyContinue)[0]   # nie claude.ps1
  if (-not $cl) { $cl = @(Get-Command (Join-Path $env:USERPROFILE '.local\bin\claude.exe') -CommandType Application -ErrorAction SilentlyContinue)[0] }   # PATH bywa bez .local\bin (Ramie 2, 30.11)
  if (-not $cl) { return @{ rc = 127; powod = 'brak claude w PATH' } }
  $zestaw = ($x.narzedzia -replace '\([^)]*\)', '') -replace '\s', ''   # same nazwy narzedzi, bez wzorcow w nawiasach
  # --allowedTools tylko zwalnia z pytania, niczego nie zamyka (pomiar 26.11, list 005: powloka i odczyt poza katalogiem przy karcie Read,Write).
  # Zamyka --tools (zestaw wbudowanych) i --strict-mcp-config (zadnych serwerow MCP z ustawien maszyny).
  $arg = '-p "{0}" --model {1} --tools "{4}" --strict-mcp-config --allowedTools "{2}" --max-turns {3}' -f $x.prompt, $x.model, $x.narzedzia, $x.tury, $zestaw
  $p = Start-Process -FilePath $cl.Source -ArgumentList $arg -WorkingDirectory $x.workdir -PassThru -WindowStyle Hidden `
       -RedirectStandardOutput (Join-Path $x.workdir 'claude_out.txt') -RedirectStandardError (Join-Path $x.workdir 'claude_err.txt')
  $null = $p.Handle                                # PS 5.1: bez tego ExitCode bywa pusty
  if (-not $p.WaitForExit(900000)) { & taskkill /T /F /PID $p.Id 2>&1 | Out-Null; return @{ rc = 124; powod = 'czas' } }
  @{ rc = $p.ExitCode; powod = '' }
}

# ---------- T5 / klucz: blad fetch ----------
function Blad-Sieci($r, $st) {
  $kl = Klasyfikuj $r.out
  if ($kl -eq 'SIEC') { if ($st.siec -ne 'brak') { Meld 'SIEĆ: brak' }; $st.siec = 'brak' }
  elseif ($kl -eq 'KLUCZ') {
    Meld ('KLUCZ NIE DZIAŁA · rc={0}' -f $r.rc); $st.bledy = [int]$st.bledy + 1
    if ($st.bledy -ge 3) { Zamknij 'po 3 bledach klucza'; $st.bledy = 0 }
  } else { Meld ('BLAD git rc={0}' -f $r.rc); $kl = 'BLAD' }
  Zapisz-Stan $st; $kl
}

# ---------- T3: swiezy klon obok, stary tylko przemianowany ----------
function Swiezy-Klon($st) {
  $C = $script:C; $st.rozjazdy = [int]$st.rozjazdy + 1
  if ($st.rozjazdy -ge 3) { Zamknij '3 rozjazdy klonu'; Zapisz-Stan $st; return 'ZAMKNIETY' }
  $url = (G 'url' @('config', '--get', 'remote.origin.url')).out.Trim()
  $kk = Wczytaj-Karte; $pel = [bool]($kk -and $kk.odpowiedz -eq 'pelna' -and -not (Podpisane "$($C.Skr)/od_domu/KARTA.md"))
  $pl = @(((G 'nowe' @('log', "origin/$($C.Galaz)..HEAD", '--name-only', '--diff-filter=AM', '--format=', '--', "$($C.Skr)/do_domu/")).out -split "`n") | Where-Object { $_ } | Sort-Object -Unique)
  $tr = @{}; foreach ($f in $pl) { $p = Join-Path $C.Klon $f; if (Test-Path $p) { $tr[$f] = (Czytaj $p).TrimEnd() } }
  $stamp = Get-Date -Format 'yyyyMMdd-HHmm'
  Rename-Item -LiteralPath $C.Klon -NewName ((Split-Path $C.Klon -Leaf) + ".rozjechany.$stamp")
  $r = G 'clone' @('clone', '-q', '--single-branch', '-b', $C.Galaz, $url, $C.Klon) (Split-Path $C.Klon -Parent)
  if ($r.rc -ne 0) { Meld ("BLAD swiezego klonu rc={0}" -f $r.rc); Zapisz-Stan $st; return 'BLAD' }
  Meld ("ROZJAZD klonu: stary jako .rozjechany.{0}; przenosze {1} plikow do_domu" -f $stamp, $tr.Count)
  foreach ($f in @($tr.Keys)) { $b = Brama-Wyjscia $tr[$f] $pel; Wyslij (Split-Path $f -Leaf) $(if ($b) { "RC: ODBITE · $b" } else { $tr[$f] }) @() }
  Zapisz-Stan $st; 'ROZJAZD'
}

# ---------- CZYNY (zl91 krok 2): kod wykonuje stale czyny, model nie dostaje powloki ----------
# pomiar 28.11 (ROZRUSZNIK_rece_pracowni_2811.md §1): przedrostek gita w --allowedTools przepuszcza --upload-pack, +refspec, sciezke poza drzewem
# git wolany tablica argumentow (bez powloki); argumenty pod wyrazeniem; martwe, dopoki KARTA nie niesie linii CZYNY:
$script:Znane = @{ BUDUJ = '^[0-9a-f]{40} [0-9a-f]{40}$'; WLEJ = '^\S{1,200} [A-Za-z0-9][\w.-]{0,40}(/[\w.-]{1,40})?$'; DRUK = '^\w[\w./-]{0,199} [1-5]$' }
# odcisk listu: tresc bez linii ODCISK-LISTU:, bez CR, bez pustych linii na koncu, zakonczona LF -> sha256 (dom: polecenie w ZWROTCE krok 2, kanon/pomiary/paczki_2311/ROZRUSZNIK_rece_pracowni_2811.md)
function Odcisk-Listu([string]$t) {
  $l = @(($t -replace "`r", '') -split "`n" | Where-Object { $_ -notmatch '^ODCISK-LISTU:' })
  $n = $l.Count; while ($n -gt 0 -and $l[$n - 1] -eq '') { $n-- }
  Sha256 ((@($l | Select-Object -First $n) -join "`n") + "`n")
}
# bramy przed czynem (T1 podpis juz przeszedl w Przetworz-List); $null = przechodzi
function Bramy-Czynow([string]$sc, [string]$tresc, $k) {
  if (-not $k.czyny.Count) { return 'CZYNY martwe: KARTA bez linii CZYNY:' }
  $a = (G 'log' @('log', '-1', '--format=%H', '--diff-filter=A', "origin/$($script:C.Galaz)", '--', $sc)).out.Trim()
  $pl = @(((G 'pliki' @('show', '--name-only', '--format=', $a)).out -split "`n") | Where-Object { $_ })
  if ($pl.Count -ne 1 -or $pl[0] -ne $sc) { return ('commit listu zmienia {0} plikow, ma byc 1' -f $pl.Count) }
  if ($tresc -notmatch '(?m)^ODCISK-LISTU:\s*([0-9a-f]{64})\s*$') { return 'brak ODCISK-LISTU' }
  if ($Matches[1] -ne (Odcisk-Listu $tresc)) { return 'ODCISK-LISTU niezgodny' }
  $null
}
# plan: wszystkie linie CZYN:/PARA:/WIADOMOSC: sprawdzone, zanim cokolwiek ruszy; zly jeden = UWAGA, zero czynow
function Plan-Czynow([string]$tresc, $k) {
  $plan = @(); $pary = @(); $wiad = ''
  foreach ($l in @(($tresc -replace "`r", '') -split "`n")) {
    if ($l -match '^CZYN:\s*(\S+)\s*(.*?)\s*$') {
      $n = $Matches[1]; $a = $Matches[2]
      if (-not $script:Znane.ContainsKey($n) -or $k.czyny -notcontains $n) { return @{ uwaga = "czyn spoza KARTY: $n" } }
      if ($a -notmatch $script:Znane[$n] -or $a -match '\.\.|^-| -') { return @{ uwaga = "zly argument czynu $n" } }
      if ($n -eq 'WLEJ' -and $k.repo -notcontains ($a -split ' ')[0]) { return @{ uwaga = 'WLEJ: repo spoza linii REPO: w KARCIE' } }
      $plan += @{ n = $n; a = $a }
    } elseif ($l -match '^PARA:\s*(.*?)\s*$') {
      $v = $Matches[1]   # najpierw do zmiennej: udane -notmatch nadpisuje $Matches (bylo: para = '<-wzor', T19/T20 ZLE 30.11-01.12)
      if ($v -notmatch '^\w[\w./-]{0,199}(<-\w[\w./-]{0,199})?$' -or $v -match '\.\.') { return @{ uwaga = 'zla PARA' } }
      $pary += $v
    } elseif ($l -match '^WIADOMOSC:\s*(.*?)\s*$') { $wiad = $Matches[1] }
  }
  if (-not $plan.Count -or $plan.Count -gt 8) { return @{ uwaga = 'czynow 0 albo ponad 8' } }
  if (@($plan | Where-Object { $_.n -eq 'BUDUJ' }).Count) {
    if (-not $pary.Count -or $pary.Count -gt 150) { return @{ uwaga = 'BUDUJ: 1-150 linii PARA:' } }
    if ($wiad -notmatch '^[^"`$\\\x00-\x1f]{1,120}$') { return @{ uwaga = 'BUDUJ: zla WIADOMOSC' } }
  }
  @{ plan = $plan; pary = $pary; wiad = $wiad }
}
# BUDUJ <sha> <drzewo>: pary CEL<-WZOR (blob z <sha> na gałęzi skrzynki) -> indeks tymczasowy -> write-tree = <drzewo> -> commit-tree (korzen, bez historii)
function Czyn-Buduj([string]$sha, [string]$drzewo, [string[]]$pary, [string]$wiad) {
  if ((G 'przodek' @('merge-base', '--is-ancestor', $sha, "origin/$($script:C.Galaz)")).rc -ne 0) { return @{ rc = 1; t = ('sha {0} spoza {1}' -f $sha.Substring(0, 8), $script:C.Galaz) } }
  $ix = Join-Path $script:C.Stan 'czyny.index'; Remove-Item $ix -Force -ErrorAction SilentlyContinue; $env:GIT_INDEX_FILE = $ix
  try {
    foreach ($p in $pary) {
      $cel, $wz = if ($p -match '^(.+)<-(.+)$') { $Matches[1], $Matches[2] } else { $p, $p }
      $b = (G 'blob' @('rev-parse', '-q', '--verify', "${sha}:$wz")).out.Trim()
      if ($b -notmatch '^[0-9a-f]{40}$' -or (G 'typ' @('cat-file', '-t', $b)).out.Trim() -ne 'blob') { return @{ rc = 1; t = "brak pliku $wz" } }
      if ((G 'ix' @('update-index', '--add', '--cacheinfo', "100644,$b,$cel")).rc -ne 0) { return @{ rc = 1; t = "indeks: $cel" } }
    }
    $tr = (G 'drzewo' @('write-tree')).out.Trim()
    if ($tr -ne $drzewo) { return @{ rc = 1; t = ('drzewo {0} zamiast {1}' -f $(if ($tr -match '^[0-9a-f]{8}') { $Matches[0] } else { '?' }), $drzewo.Substring(0, 8)) } }
    $c = (G 'ct' @('-c', 'user.name=Orkiestrator', '-c', 'user.email=noreply@nowespojrzenie.pl', '-c', 'commit.gpgsign=false', 'commit-tree', $tr, '-m', $wiad)).out.Trim()
    if ($c -notmatch '^[0-9a-f]{40}$') { return @{ rc = 1; t = 'commit-tree' } }
    @{ rc = 0; t = ('drzewo {0} · commit {1} · plikow {2}' -f $tr.Substring(0, 8), $c.Substring(0, 8), $pary.Count); commit = $c }
  } finally { Remove-Item Env:GIT_INDEX_FILE -ErrorAction SilentlyContinue; Remove-Item $ix -Force -ErrorAction SilentlyContinue }
}
# WLEJ <repo z KARTY> <galaz>: zwykly push bez '+' i bez --force - git sam odbija nie-fast-forward; wlewa tylko w pusta albo gotowa przestrzen
function Czyn-Wlej([string]$url, [string]$gal, [string]$commit) {
  $p = G 'przed' @('ls-remote', $url, "refs/heads/$gal")
  $przed = if ($p.rc -ne 0) { 'nieznane' } elseif ($p.out -match '^([0-9a-f]{8})') { $Matches[1] } else { 'brak' }
  $r = G 'wlej' @('push', '-q', $url, "${commit}:refs/heads/$gal")
  @{ rc = $r.rc; t = ('{0} przed={1} po={2}' -f $gal, $przed, $(if ($r.rc -eq 0) { $commit.Substring(0, 8) } else { Klasyfikuj $r.out })) }
}
# DRUK <sciezka w klonie> <1-5>
function Czyn-Druk([string]$rel, [int]$n) {
  $kl = [IO.Path]::GetFullPath($script:C.Klon).TrimEnd('\', '/'); $f = [IO.Path]::GetFullPath((Join-Path $kl $rel))
  if (-not $f.StartsWith($kl + [IO.Path]::DirectorySeparatorChar) -or -not (Test-Path -LiteralPath $f -PathType Leaf)) { return @{ rc = 1; t = 'plik poza klonem albo brak' } }
  try { for ($i = 0; $i -lt $n; $i++) { if ($script:DrukStub) { & $script:DrukStub $f } else { Start-Process -FilePath $f -Verb Print -WindowStyle Hidden } } }
  catch { return @{ rc = 1; t = 'druk: ' + $_.Exception.GetType().Name } }
  @{ rc = 0; t = ('{0} x{1}' -f (Split-Path $f -Leaf), $n) }
}
function Wykonaj-Czyny([string]$sc, [string]$tresc, $k) {
  $u = Bramy-Czynow $sc $tresc $k; $pl = $null
  if (-not $u) { $pl = Plan-Czynow $tresc $k; if ($pl.uwaga) { $u = $pl.uwaga } }
  if ($u) { Meld ("CZYNY UWAGA {0}: {1} (0 czynow)" -f (Split-Path $sc -Leaf), $u); return @{ wynik = 'CZYNY-UWAGA'; ok = 0; linie = @("UWAGA: $u · 0 czynow") } }
  $lin = @(); $commit = $null; $ok = 0
  foreach ($c in $pl.plan) {
    $a = $c.a -split ' '
    $r = switch ($c.n) {
      'BUDUJ' { Czyn-Buduj $a[0] $a[1] $pl.pary $pl.wiad }
      'WLEJ'  { if ($commit) { Czyn-Wlej $a[0] $a[1] $commit } else { @{ rc = 1; t = 'WLEJ bez udanego BUDUJ' } } }
      'DRUK'  { Czyn-Druk $a[0] ([int]$a[1]) }
    }
    if ($r.commit) { $commit = $r.commit }
    $lin += ('RC: CZYN {0} rc={1} · {2}' -f $c.n, $r.rc, $r.t)
    if ($r.rc -ne 0) { break }
    $ok++
  }
  Meld ("CZYNY {0}: {1}/{2} wykonane" -f (Split-Path $sc -Leaf), $ok, $pl.plan.Count)
  @{ wynik = 'CZYNY'; ok = $ok; linie = $lin }
}

# ---------- jeden list ----------
function Przetworz-List([string]$sc, [string]$tresc, [string]$sha, $k, $st) {
  $nazwa = Split-Path $sc -Leaf; $lin = @($tresc -split "`n")
  $odb = if ($lin.Count -gt 200) { 'ksztalt-dlugosc' } elseif (($lin[0] -replace '^\uFEFF', '').Trim() -ne 'OD: dom') { 'ksztalt-nadawca' } else { Podpisane $sc }
  if ($odb) { Meld ("ODBITY list {0}: {1} (0 budzen, plik nietkniety)" -f $nazwa, $odb); $st.przetworzone = @($st.przetworzone) + "$sha|ODBITY"; return 'ODBITY' }
  $t = Sek
  $st.budzenia = @(@($st.budzenia) | Where-Object { [int64]$_ -gt $t - 3600 })
  if ($st.budzenia.Count -ge $k.limit) { Raz $st ('limit' + (Get-Date -Format 'yyyyMMddHH')) ("LIMIT {0}/h osiagniety; list {1} czeka" -f $k.limit, $nazwa); return 'LIMIT' }
  if ($tresc -match '(?m)^CZYN:') {                       # CZYNY: bez modelu; liczy sie do limitu jak budzenie
    $st.budzenia = @($st.budzenia) + $t; $x = Wykonaj-Czyny $sc $tresc $k
    $tekst = 'LIST: {0} · RC: 0 · CZAS: {1} · PLIK LOKALNY: meldunek.txt · LICZBY: czyny={2}' -f $nazwa, [int]((Sek) - $t), $x.ok
    foreach ($l in $x.linie) { $tekst += "`n" + ($l -replace '[\w.%+-]+@[\w-]+\.[\w.-]+', '[x]' -replace '\d{9,}', '[x]') }
    $b = Brama-T2 $tekst; if ($b) { Meld ("ODBITE PRZED PUSHEM {0} (list {1})" -f $b, $nazwa); $tekst = "RC: ODBITE · $b" }
    $st.przetworzone = @($st.przetworzone) + "$sha|$($x.wynik)"; Zapisz-Stan $st
    Wyslij ('{0}_{1}_odp.md' -f (Get-Date -Format 'yyyyMMdd-HHmm'), ($nazwa -replace '\.md$', '')) $tekst @($sc); return $x.wynik
  }
  $n = 0; $pr = @($st.proby | Where-Object { $_ -like "$sha|*" })[0]          # T4: "sha|n|sek"
  if ($pr) { $f = $pr -split '\|'; $n = [int]$f[1]; if ($t - [int64]$f[2] -lt 600) { return 'CZEKA' } }
  $model = $k.model; if ($tresc -match '(?m)^MODEL:\s*(haiku|sonnet|opus)\b' -and $k.modele -contains $Matches[1]) { $model = $Matches[1] }
  $bez = $nazwa -replace '[^\w.-]', '_'; $wd = Join-Path $script:C.Stan "praca\$bez"
  if (Test-Path $wd) { Remove-Item -Recurse -Force $wd }
  Zapisz-Plik (Join-Path $wd 'KARTA.md') $k.tekst; Zapisz-Plik (Join-Path $wd 'list.md') $tresc
  $w = Wywolaj-Model @{ workdir = $wd; prompt = $k.prompt; model = $model; narzedzia = $k.narzedzia; tury = $k.tury }
  $czas = [int]((Sek) - $t); $st.budzenia = @($st.budzenia) + $t; $st.listy = [int]$st.listy + 1
  $st.proby = @(@($st.proby) | Where-Object { $_ -notlike "$sha|*" })
  $stamp = Get-Date -Format 'yyyyMMdd-HHmm'; $baza = $nazwa -replace '\.md$', ''; $op = Join-Path $wd 'odpowiedz.md'
  if ($w.rc -eq 0 -and (Test-Path $op)) {
    $wyn = Join-Path $script:C.Stan "wyniki\$bez.odpowiedz.md"; $odp = Czytaj $op; Zapisz-Plik $wyn $odp
    if ($k.odpowiedz -eq 'pelna') { $tekst = Pelna $nazwa $czas (Split-Path $wyn -Leaf) $odp; $b = if ($null -eq $tekst) { 'poswiadczenie' } else { Brama-Pelna $tekst } }
    else { $tekst = Szablon $nazwa $czas (Split-Path $wyn -Leaf) $odp; $b = Brama-T2 $tekst }
    if ($b) { Meld ("ODBITE PRZED PUSHEM {0} (list {1})" -f $b, $nazwa); $tekst = "RC: ODBITE · $b" }
    $st.przetworzone = @($st.przetworzone) + "$sha|OK"; Zapisz-Stan $st
    Wyslij "${stamp}_${baza}_odp.md" $tekst @($sc); return 'ODPOWIEDZ'
  }
  $n++; $powod = if ($w.rc -ne 0) { if ($w.powod) { $w.powod } else { 'rc' } } else { 'brak pliku' }
  $tekst = "RC: {0} · LIST: {1} · BEZ ODPOWIEDZI ({2})" -f $w.rc, $nazwa, $powod
  foreach ($pl in 'claude_err.txt', 'claude_out.txt') {     # ogon wyjscia claude -p: bez niego rc=1 jest z repo nieczytelne (25.11, list 001)
    $pp = Join-Path $wd $pl; if (-not (Test-Path $pp)) { continue }
    $og = @((Czytaj $pp) -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -Last 5 | ForEach-Object {
      $l = ($_ -replace 'github_pat_\w+|gh[pousr]_\w{20,}|-----BEGIN|AKIA\w{12,}|\bsk-[\w-]{8,}', '[x]' -replace '[\w.%+-]+@[\w-]+\.[\w.-]+', '[x]' -replace '\d{9,}', '[x]')
      if ($l.Length -gt 200) { $l.Substring(0, 200) } else { $l } })
    foreach ($l in $og) { $tekst += "`nUWAGA: $pl · $l" }
  }
  if (Brama-T2 $tekst) { $tekst = "RC: {0} · LIST: {1} · BEZ ODPOWIEDZI ({2}) · ogon wyjscia odbity przez brame" -f $w.rc, $nazwa, $powod }
  if ($n -ge 3) {
    Meld ("PORZUCONY list {0} po 3 probach" -f $nazwa); $st.przetworzone = @($st.przetworzone) + "$sha|PORZUCONY"; Zapisz-Stan $st
    Wyslij "${stamp}_${baza}_b$n.md" $tekst @($sc); return 'PORZUCONY'
  }
  $st.proby = @($st.proby) + ("{0}|{1}|{2}" -f $sha, $n, $t); Zapisz-Stan $st
  Wyslij "${stamp}_${baza}_b$n.md" $tekst @(); 'BLAD-MODELU'
}

# ---------- jeden bieg ----------
function Bieg-Wew {
  $C = $script:C; $g = $C.Galaz
  if (Test-Path (Join-Path $C.Stan 'ZAMKNIETY')) { Pisz 'ZAMKNIĘTY: usun plik ZAMKNIETY w katalogu stanu, aby ruszyc'; return 'ZAMKNIETY' }
  $st = Wczytaj-Stan; $st.biegi = [int]$st.biegi + 1
  $r = G 'fetch' @('fetch', '-q', 'origin', $g)
  if ($r.rc -ne 0) { return (Blad-Sieci $r $st) }
  if ($st.siec -eq 'brak') { Meld 'SIEĆ: jest'; $st.siec = 'ok' }
  $st.bledy = 0
  $ah = (G 'ahead' @('rev-list', '--count', "origin/$g..HEAD")).out.Trim()
  if ($ah -notmatch '^\d+$') { Meld "BLAD rev-list: $ah"; Zapisz-Stan $st; return 'BLAD' }
  if ([int]$ah -gt 0) {                                   # T3: niewyslane commity
    $p = Wypchnij
    if ($p.k -eq 'KLUCZ' -or $p.k -eq 'SIEC') { return (Blad-Sieci $p $st) }
    if ($p.k -ne 'OK') { return (Swiezy-Klon $st) }
  }
  $st.rozjazdy = 0
  $m = G 'merge' @('merge', '-q', '--ff-only', "origin/$g")
  if ($m.rc -ne 0) { Meld ("BLAD merge --ff-only rc={0}" -f $m.rc); Zapisz-Stan $st; return 'BLAD' }
  $od = "$($C.Skr)/od_domu/"; $wynik = 'BRAK'
  $kand = @(((G 'lstree' @('ls-tree', '-r', '--name-only', "origin/$g", '--', $od)).out -split "`n") |
           Where-Object { $_ -match '\.md$' -and $_ -notmatch '/KARTA\.md$' } | Sort-Object { Split-Path $_ -Leaf })
  if ($kand.Count) {
    $k = Wczytaj-Karte
    if (-not (Test-Path $C.Signers)) { $wynik = 'BRAK-SIGNERS'; Raz $st 'signers' 'BRAK allowed_signers - listy czekaja' }
    elseif (-not $k) { $wynik = 'BRAK-KARTY'; Raz $st 'karta' 'BRAK KARTY (KARTA.md) - listy czekaja' }
    elseif ($o = Podpisane "${od}KARTA.md") { $wynik = 'KARTA-OBCA'; Raz $st "obca$o" "KARTA OBCA ($o) - 0 budzen, listy czekaja" }
    else {
      $sprzat = @()
      foreach ($sc in $kand) {
        $t = (G 'show' @('show', "origin/${g}:$sc")).out; $sha = Sha256 $t
        $zn = @($st.przetworzone | Where-Object { $_ -like "$sha|*" })[0]
        if ($zn) { if ($zn -notlike '*|ODBITY') { $sprzat += $sc } elseif ($wynik -eq 'BRAK') { $wynik = 'ODBITY' }; continue }   # ta sama tresc juz obsluzona
        $wynik = Przetworz-List $sc $t $sha $k $st
        if ($wynik -ne 'ODBITY') { break }
      }
      if ($sprzat.Count) { Wyslij '' '' $sprzat }
    }
  }
  Stan-Repo $st $wynik
  if ($st.tetno -ne (Get-Date -Format 'yyyy-MM-dd')) {     # tetno: raz na dobe, jedyny slad zycia widoczny z repo
    $st.tetno = Get-Date -Format 'yyyy-MM-dd'
    Wyslij 'TETNO.md' ('LIST: TETNO · RC: 0 · CZAS: 0 · PLIK LOKALNY: meldunek.txt · LICZBY: wersja={0} biegi={1} listy={2} wynik={3}' -f $script:Wersja, $st.biegi, $st.listy, $wynik) @()
    $st.biegi = 0; $st.listy = 0
  }
  Zapisz-Stan $st; $wynik
}

function Invoke-Bieg($c) {
  $script:C = $c
  if (-not (Test-Path $c.Stan)) { New-Item -ItemType Directory -Force -Path $c.Stan | Out-Null }
  $lock = Join-Path $c.Stan 'rozrusznik.lock'
  if (Test-Path $lock) {
    $wiek = ((Get-Date) - (Get-Item $lock).LastWriteTime).TotalMinutes
    if ($wiek -lt 20) { Pisz 'BLOKADA: inny bieg trwa'; return 'BLOKADA' }
    Meld ("BLOKADA stara ({0} min) zdjeta" -f [int]$wiek); Remove-Item $lock -Force
  }
  Zapisz-Plik $lock ("{0}|{1}" -f $PID, (Get-Date -Format 'o'))
  try { Bieg-Wew } finally { Remove-Item $lock -Force -ErrorAction SilentlyContinue }
}

# ---------- -Test: 23 tory na repo lokalnych ----------
function Git-Cicho([string[]]$a) { & git @a 2>&1 | Out-Null }
function Nowy-Swiat([string]$nazwa) {
  $d = Join-Path $script:Korzen $nazwa; $gl = 'eksperyment/przeplyw'
  $w = @{ Dir = $d; G = $gl; Remote = (Join-Path $d 'remote.git'); Dom = (Join-Path $d 'dom'); Mach = (Join-Path $d 'KLON') }
  New-Item -ItemType Directory -Force -Path $d | Out-Null
  Git-Cicho @('init', '-q', '--bare', $w.Remote); Git-Cicho @('-C', $w.Remote, 'symbolic-ref', 'HEAD', "refs/heads/$gl")
  Git-Cicho @('clone', '-q', $w.Remote, $w.Dom); Git-Cicho @('-C', $w.Dom, 'checkout', '-q', '-b', $gl)
  Dom-Plik $w 'od_domu/KARTA.md' "# KARTA`nMODEL: haiku`nLIMIT: 6/h`n" $true
  Git-Cicho @('clone', '-q', '-b', $gl, $w.Remote, $w.Mach)
  $w.Ctx = @{ Maszyna = 'ramie2'; Skr = 'ramie2'; Klon = $w.Mach; Galaz = $gl; Stan = (Join-Path $d 'stan'); Signers = $script:Signers }
  $w
}
function Dom-Plik($w, [string]$rel, [string]$tresc, [bool]$podpis) {
  Git-Cicho @('-C', $w.Dom, 'pull', '-q', '--ff-only', 'origin', $w.G)
  Zapisz-Plik (Join-Path $w.Dom "ramie2/$rel") $tresc; Git-Cicho @('-C', $w.Dom, 'add', '-A')
  $a = @('-C', $w.Dom, '-c', 'user.name=dom', '-c', 'user.email=dom@invalid')
  $a += if ($podpis) { @('-c', 'gpg.format=ssh', '-c', 'gpg.ssh.program=ssh-keygen', '-c', "user.signingkey=$($script:KluczPriv)", '-c', 'commit.gpgsign=true') } else { @('-c', 'commit.gpgsign=false') }
  Git-Cicho ($a + @('commit', '-q', '-m', "dom $rel")); Git-Cicho @('-C', $w.Dom, 'push', '-q', 'origin', $w.G)
}
function Mach-Commit($w, [string]$rel, [string]$tresc) {
  Zapisz-Plik (Join-Path $w.Mach "ramie2/$rel") $tresc; Git-Cicho @('-C', $w.Mach, 'add', '-A'); Git-Cicho (@('-C', $w.Mach) + $script:Ja + @('commit', '-q', '-m', 'niewyslany'))
}
function Pliki-Dom($w, [string]$kat) {
  Git-Cicho @('-C', $w.Dom, 'pull', '-q', '--ff-only', 'origin', $w.G)
  @(Get-ChildItem (Join-Path $w.Dom "ramie2/$kat") -File -ErrorAction SilentlyContinue | Where-Object { @('KARTA.md', 'TETNO.md', 'STAN.md') -notcontains $_.Name })
}
function Meldunek-Zawiera($w, [string]$wzor) { $p = Join-Path $w.Ctx.Stan 'meldunek.txt'; (Test-Path $p) -and ((Czytaj $p) -match $wzor) }
function Stan-Zmien($w, [scriptblock]$zm) { $script:C = $w.Ctx; New-Item -ItemType Directory -Force -Path $w.Ctx.Stan | Out-Null; $s = Wczytaj-Stan; & $zm $s; Zapisz-Stan $s; $s }
function Start-Toru([string]$nazwa, [string]$uwaga = 'ok', [int]$rc = 0) {
  $script:Wstrzyk = @{}; $script:Licz = @{}; $script:Wywolania = 0; $script:DrukStub = $null; $script:UwagaTest = $uwaga; $script:RcTest = $rc; $script:OdpTest = $null
  $script:ModelStub = { param($x) $script:Wywolania++
    if ($script:RcTest -eq 0) { Zapisz-Plik (Join-Path $x.workdir 'odpowiedz.md') $(if ($script:OdpTest) { $script:OdpTest } else { "LICZBY: a=1 b=2`nUWAGA: " + $script:UwagaTest + "`n" }) }
    @{ rc = $script:RcTest; powod = '' } }
  Nowy-Swiat $nazwa
}
# swiat czynow: repo docelowe cel.git, zrodla w ramie2/src, KARTA z CZYNY: (gdy $zywe), druk podmieniony
function Swiat-Czynow([string]$nazwa, [bool]$zywe = $true) {
  $w = Start-Toru $nazwa; $w.Cel = Join-Path $w.Dir 'cel.git'; Git-Cicho @('init', '-q', '--bare', $w.Cel)
  if ($zywe) { Dom-Plik $w 'od_domu/KARTA.md' ("# KARTA`nMODEL: haiku`nLIMIT: 6/h`nCZYNY: BUDUJ WLEJ DRUK`nREPO: {0}`n" -f $w.Cel) $true }
  Dom-Plik $w 'src/a.txt' "alfa`n" $true; Dom-Plik $w 'src/b.txt' "beta`n" $true
  $w.Src = ((& git -C $w.Dom rev-parse HEAD) | Out-String).Trim()
  $script:Druki = @(); $script:DrukStub = { param($f) $script:Druki += $f }
  $w
}
# drzewo wzorcowe niezaleznie od rozrusznika: pliki na dysku, git add, write-tree (jak list 016)
function Drzewo-Wzor($w) {
  $d = Join-Path $w.Dir 'wzor'; Git-Cicho @('init', '-q', $d)
  Zapisz-Plik (Join-Path $d 'x/a.txt') "alfa`n"; Zapisz-Plik (Join-Path $d 'b.txt') "beta`n"; Zapisz-Plik (Join-Path $d 'ramie2/src/a.txt') "alfa`n"
  Git-Cicho @('-C', $d, '-c', 'core.autocrlf=false', 'add', '-A'); ((& git -C $d write-tree) | Out-String).Trim()
}
function List-Czynow([string]$cialo) { $t = "OD: dom`n" + $cialo; $t + 'ODCISK-LISTU: ' + (Odcisk-Listu $t) + "`n" }
function Pary-Czynow { "PARA: x/a.txt<-ramie2/src/a.txt`nPARA: b.txt<-ramie2/src/b.txt`nPARA: ramie2/src/a.txt`nWIADOMOSC: szkielet probny`n" }
function Odp-Listu($w, [string]$baza) { $f = @(Pliki-Dom $w 'do_domu' | Where-Object { $_.Name -like "*_${baza}_odp.md" })[0]; if ($f) { Czytaj $f.FullName } else { '' } }
function Refy-Celu($w) { @(& git -C $w.Cel for-each-ref --format='%(refname) %(objectname)' 2>$null | Where-Object { $_ }) }
$script:List = "OD: dom`nZadanie: policz cos`n"
$script:Tory = [ordered]@{
  'T01 brak listu: 0 budzen, tetno raz na dobe' = { $w = Start-Toru 't01'
    $r = Invoke-Bieg $w.Ctx; [void](Invoke-Bieg $w.Ctx)
    $n = (& git -C $w.Remote log --oneline -- ramie2/do_domu/TETNO.md | Measure-Object).Count
    $r -eq 'BRAK' -and $script:Wywolania -eq 0 -and $n -eq 1 }
  'T02 nowy list -> 1 odpowiedz, list skasowany; ta sama nazwa znow -> budzi' = { $w = Start-Toru 't02'
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $true; $r = Invoke-Bieg $w.Ctx
    $od = (Pliki-Dom $w 'do_domu').Count; $li = (Pliki-Dom $w 'od_domu').Count
    Dom-Plik $w 'od_domu/20261124-1000_a.md' ($script:List + "drugi`n") $true; $r2 = Invoke-Bieg $w.Ctx
    $r -eq 'ODPOWIEDZ' -and $od -eq 1 -and $li -eq 0 -and $r2 -eq 'ODPOWIEDZ' -and $script:Wywolania -eq 2 }
  'T03 ten sam sha nie budzi drugi raz' = { $w = Start-Toru 't03'
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $true; [void](Invoke-Bieg $w.Ctx)
    Dom-Plik $w 'od_domu/20261124-1005_b.md' $script:List $true; [void](Invoke-Bieg $w.Ctx)
    $script:Wywolania -eq 1 -and (Pliki-Dom $w 'od_domu').Count -eq 0 }
  'T04 blokada (swieza stoi, stara zdejmowana)' = { $w = Start-Toru 't04'
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $true
    New-Item -ItemType Directory -Force -Path $w.Ctx.Stan | Out-Null; $lk = Join-Path $w.Ctx.Stan 'rozrusznik.lock'; Zapisz-Plik $lk '1|x'
    $r1 = Invoke-Bieg $w.Ctx; $w1 = $script:Wywolania
    (Get-Item $lk).LastWriteTime = (Get-Date).AddMinutes(-30); [void](Invoke-Bieg $w.Ctx)
    $r1 -eq 'BLOKADA' -and $w1 -eq 0 -and $script:Wywolania -eq 1 -and -not (Test-Path $lk) }
  'T05 zly klucz: meldunek, 0 budzen, ZAMKNIETY po 3' = { $w = Start-Toru 't05'
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $true
    $script:Wstrzyk['fetch'] = @{ rc = 128; out = 'git@host: Permission denied (publickey).' }
    1..3 | ForEach-Object { [void](Invoke-Bieg $w.Ctx) }; $l = $script:Licz['fetch']; $r4 = Invoke-Bieg $w.Ctx
    $script:Wywolania -eq 0 -and (Meldunek-Zawiera $w 'KLUCZ NIE DZIAŁA') -and $r4 -eq 'ZAMKNIETY' -and $script:Licz['fetch'] -eq $l }
  'T06 limit 6/h' = { $w = Start-Toru 't06'
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $true
    [void](Stan-Zmien $w { param($s) $s.budzenia = @(1..6 | ForEach-Object { (Sek) - 60 * $_ }) })
    $r = Invoke-Bieg $w.Ctx; $r -eq 'LIMIT' -and $script:Wywolania -eq 0 -and (Meldunek-Zawiera $w 'LIMIT') }
  'T07 T1 list niepodpisany -> ODBITY; karta niepodpisana -> 0 budzen' = { $w = Start-Toru 't07'
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $false; $r = Invoke-Bieg $w.Ctx
    Dom-Plik $w 'od_domu/KARTA.md' "# KARTA`nMODEL: opus`nNARZEDZIA: Bash`n" $false
    Dom-Plik $w 'od_domu/20261124-1100_b.md' ($script:List + "b`n") $true; $r2 = Invoke-Bieg $w.Ctx
    $r -eq 'ODBITY' -and $r2 -eq 'KARTA-OBCA' -and $script:Wywolania -eq 0 -and (Meldunek-Zawiera $w 'ODBITY') }
  'T08 T2 e-mail w odpowiedzi -> ODBITE, adresu nie ma w do_domu' = { $w = Start-Toru 't08' 'pisz do jan.kowalski@example.com'
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $true; [void](Invoke-Bieg $w.Ctx)
    $f = Pliki-Dom $w 'do_domu'; $t = if ($f.Count -eq 1) { Czytaj $f[0].FullName } else { '@' }
    $script:Wywolania -eq 1 -and $t -match 'ODBITE' -and $t -notmatch '@' -and (Meldunek-Zawiera $w 'ODBITE PRZED PUSHEM email') }
  'T09 T3 konflikt: klon .rozjechany, plik dojechal, bez reset' = { $w = Start-Toru 't09'
    Mach-Commit $w 'do_domu/20261124-0900_x.md' "LIST: x · RC: 0 · CZAS: 1 · PLIK LOKALNY: x · LICZBY: n=1`n"
    Dom-Plik $w 'do_domu/20261124-0900_x.md' "LIST: inna tresc`n" $false
    $r = Invoke-Bieg $w.Ctx
    $stare = @(Get-ChildItem $w.Dir -Directory | Where-Object { $_.Name -like 'KLON.rozjechany.*' }).Count
    [void](Pliki-Dom $w 'do_domu'); $t = Czytaj (Join-Path $w.Dom 'ramie2/do_domu/20261124-0900_x.md')
    $r -eq 'ROZJAZD' -and $stare -eq 1 -and $t -match 'LICZBY: n=1' }
  'T10 T4 rc!=0: BEZ ODPOWIEDZI, 10 min przerwy, PORZUCONY po 3' = { $w = Start-Toru 't10' 'ok' 1
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $true
    [void](Invoke-Bieg $w.Ctx); $a = $script:Wywolania
    $bez = @(Pliki-Dom $w 'do_domu' | Where-Object { (Czytaj $_.FullName) -match 'BEZ ODPOWIEDZI' }).Count
    [void](Invoke-Bieg $w.Ctx); $b = $script:Wywolania
    $post = { param($s) $s.proby = @(@($s.proby) | ForEach-Object { $f = $_ -split '\|'; '{0}|{1}|{2}' -f $f[0], $f[1], ((Sek) - 900) }) }
    [void](Stan-Zmien $w $post); [void](Invoke-Bieg $w.Ctx); [void](Stan-Zmien $w $post); $r3 = Invoke-Bieg $w.Ctx
    $a -eq 1 -and $bez -eq 1 -and $b -eq 1 -and $script:Wywolania -eq 3 -and $r3 -eq 'PORZUCONY' -and (Pliki-Dom $w 'od_domu').Count -eq 0 -and (Meldunek-Zawiera $w 'PORZUCONY') }
  'T11 T5 brak sieci: SIEC brak, nie liczy sie do bledow klucza' = { $w = Start-Toru 't11'
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $true
    $script:Wstrzyk['fetch'] = @{ rc = 128; out = "fatal: unable to access 'https://x/': Could not resolve host: x" }
    1..4 | ForEach-Object { [void](Invoke-Bieg $w.Ctx) }; $s = Stan-Zmien $w { param($s) }
    $script:Wywolania -eq 0 -and (Meldunek-Zawiera $w 'SIEĆ: brak') -and $s.siec -eq 'brak' -and [int]$s.bledy -eq 0 -and -not (Test-Path (Join-Path $w.Ctx.Stan 'ZAMKNIETY')) }
  'T12 T3 wyscig: push odrzucony -> rebase -> wyslane, bez rozjazdu' = { $w = Start-Toru 't12'
    Mach-Commit $w 'do_domu/20261124-0900_y.md' "LIST: y · RC: 0 · CZAS: 1 · PLIK LOKALNY: y · LICZBY: n=1`n"
    Dom-Plik $w 'do_domu/inny.md' "LIST: dom`n" $false
    $r = Invoke-Bieg $w.Ctx
    $r -eq 'BRAK' -and @(Get-ChildItem $w.Dir -Directory | Where-Object { $_.Name -like 'KLON.rozjechany.*' }).Count -eq 0 -and @(Pliki-Dom $w 'do_domu' | Where-Object { $_.Name -like '*_y.md' }).Count -eq 1 }
  'T13 STAN.md: odbity list -> slad w repo raz; ten sam wynik nie robi drugiego commita' = { $w = Start-Toru 't13'
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $false; $r = Invoke-Bieg $w.Ctx; $r2 = Invoke-Bieg $w.Ctx
    $n = (& git -C $w.Remote log --oneline -- ramie2/do_domu/STAN.md | Measure-Object).Count
    $t = (& git -C $w.Remote show "refs/heads/$($w.G):ramie2/do_domu/STAN.md") -join "`n"
    $r -eq 'ODBITY' -and $r2 -eq 'ODBITY' -and $n -eq 1 -and $t -match 'STAN: ODBITY' -and $t -match 'MELD: .*ODBITY list' -and $script:Wywolania -eq 0 }
  'T14 STAN.md: brak listu i obsluzony list -> bez STAN.md' = { $w = Start-Toru 't14'
    [void](Invoke-Bieg $w.Ctx); Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $true; $r = Invoke-Bieg $w.Ctx
    $n = (& git -C $w.Remote log --oneline -- ramie2/do_domu/STAN.md | Measure-Object).Count
    $r -eq 'ODPOWIEDZ' -and $n -eq 0 }
  'T15 STAN.md: LIMIT raz, po godzinie znow (list czeka); powrot do OK nadpisuje na OK' = { $w = Start-Toru 't15'
    Dom-Plik $w 'od_domu/20261124-1000_a.md' $script:List $true
    [void](Stan-Zmien $w { param($s) $s.budzenia = @(1..6 | ForEach-Object { (Sek) - 60 * $_ }) })
    [void](Invoke-Bieg $w.Ctx); [void](Invoke-Bieg $w.Ctx)
    $n1 = (& git -C $w.Remote log --oneline -- ramie2/do_domu/STAN.md | Measure-Object).Count
    [IO.File]::AppendAllText((Join-Path $w.Ctx.Stan 'meldunek.txt'), "t15 runda druga`r`n", $script:U8)   # tresc STAN.md niesie minute: bez tej linii drugi zapis w tej samej minucie jest identyczny i commit nie powstaje (pomiar Pracowni 25.11)
    [void](Stan-Zmien $w { param($s) $s.stanczas = (Sek) - 4000 }); [void](Invoke-Bieg $w.Ctx)
    $n2 = (& git -C $w.Remote log --oneline -- ramie2/do_domu/STAN.md | Measure-Object).Count
    [void](Stan-Zmien $w { param($s) $s.budzenia = @() }); $r = Invoke-Bieg $w.Ctx
    $t = (& git -C $w.Remote show "refs/heads/$($w.G):ramie2/do_domu/STAN.md") -join "`n"
    $n1 -eq 1 -and $n2 -eq 2 -and $r -eq 'ODPOWIEDZ' -and $t -match 'STAN: OK' }
  'T16 CZYNY martwe: KARTA bez CZYNY: -> UWAGA, 0 czynow, 0 budzen' = { $w = Swiat-Czynow 't16' $false
    Dom-Plik $w 'od_domu/20261129-1000_c.md' (List-Czynow ("CZYN: DRUK ramie2/src/a.txt 1`n")) $true; $r = Invoke-Bieg $w.Ctx
    $t = Odp-Listu $w '20261129-1000_c'
    $r -eq 'CZYNY-UWAGA' -and $t -match 'martwe' -and $script:Druki.Count -eq 0 -and $script:Wywolania -eq 0 -and (Pliki-Dom $w 'od_domu').Count -eq 0 }
  'T17 zly ODCISK-LISTU albo drugi plik w commicie listu -> UWAGA, 0 czynow' = { $w = Swiat-Czynow 't17'
    Dom-Plik $w 'od_domu/20261129-1000_c1.md' ((List-Czynow "CZYN: DRUK ramie2/src/a.txt 1`n") + "CZYN: DRUK ramie2/src/b.txt 1`n") $true; $r1 = Invoke-Bieg $w.Ctx
    Zapisz-Plik (Join-Path $w.Dom 'ramie2/obok.md') "obok`n"
    Dom-Plik $w 'od_domu/20261129-1001_c2.md' (List-Czynow "CZYN: DRUK ramie2/src/a.txt 1`n") $true; $r2 = Invoke-Bieg $w.Ctx
    $r1 -eq 'CZYNY-UWAGA' -and (Odp-Listu $w '20261129-1000_c1') -match 'niezgodny' -and $r2 -eq 'CZYNY-UWAGA' -and (Odp-Listu $w '20261129-1001_c2') -match 'plikow' -and $script:Druki.Count -eq 0 }
  'T18 czyn spoza KARTY, --upload-pack, ; w sciezce, .., repo spoza KARTY -> UWAGA, 0 czynow' = { $w = Swiat-Czynow 't18'
    $zle = @("CZYN: USUN_TAG v1.8.1", "CZYN: WLEJ --upload-pack=touch main", "CZYN: DRUK ramie2/src/a.txt;calc 1", "CZYN: DRUK ../../x.txt 1", "CZYN: WLEJ https://github.com/obcy/x.git main")
    $wyn = @(); $i = 0
    foreach ($z in $zle) { $i++; Dom-Plik $w "od_domu/20261129-110${i}_z$i.md" (List-Czynow ("CZYN: DRUK ramie2/src/a.txt 1`n" + $z + "`n")) $true; $wyn += Invoke-Bieg $w.Ctx }
    @($wyn | Where-Object { $_ -eq 'CZYNY-UWAGA' }).Count -eq 5 -and $script:Druki.Count -eq 0 -and (Refy-Celu $w).Count -eq 0 -and $script:Wywolania -eq 0 }
  'T19 czysty: BUDUJ = drzewo wzorcowe, WLEJ w pusta galaz, DRUK x2; 0 budzen' = { $w = Swiat-Czynow 't19'; $dz = Drzewo-Wzor $w
    Dom-Plik $w 'od_domu/20261129-1200_ok.md' (List-Czynow ("CZYN: BUDUJ {0} {1}`nCZYN: WLEJ {2} szkielet`nCZYN: DRUK ramie2/src/a.txt 2`n{3}" -f $w.Src, $dz, $w.Cel, (Pary-Czynow))) $true
    $r = Invoke-Bieg $w.Ctx; $t = Odp-Listu $w '20261129-1200_ok'
    $tr = ((& git -C $w.Cel rev-parse 'refs/heads/szkielet^{tree}' 2>$null) | Out-String).Trim(); $ile = ((& git -C $w.Cel rev-list --count refs/heads/szkielet 2>$null) | Out-String).Trim()
    Write-Host ('    T19 odp: {0} · tr={1} dz={2} ile={3}' -f ($t -replace "`n", ' | '), $tr, $dz, $ile)   # powod porazki widoczny w -Test (30.11: 21/23 na trzech maszynach)
    $r -eq 'CZYNY' -and $tr -eq $dz -and $ile -eq '1' -and $script:Druki.Count -eq 2 -and ([regex]::Matches($t, 'rc=0')).Count -eq 3 -and $t -match 'czyny=3' -and $script:Wywolania -eq 0 }
  'T20 WLEJ na rozjechana galaz odbity (cel bez zmian); BUDUJ ze zlym drzewem staje przed WLEJ' = { $w = Swiat-Czynow 't20'; $dz = Drzewo-Wzor $w
    Git-Cicho @('-C', (Join-Path $w.Dir 'wzor'), '-c', 'user.name=x', '-c', 'user.email=x@invalid', '-c', 'commit.gpgsign=false', 'commit', '-q', '-m', 'obcy')
    Git-Cicho @('-C', (Join-Path $w.Dir 'wzor'), 'push', '-q', $w.Cel, 'HEAD:refs/heads/main'); $przed = Refy-Celu $w
    Dom-Plik $w 'od_domu/20261129-1300_r.md' (List-Czynow ("CZYN: BUDUJ {0} {1}`nCZYN: WLEJ {2} main`nCZYN: DRUK ramie2/src/a.txt 1`n{3}" -f $w.Src, $dz, $w.Cel, (Pary-Czynow))) $true
    $r1 = Invoke-Bieg $w.Ctx; $t1 = Odp-Listu $w '20261129-1300_r'
    Dom-Plik $w 'od_domu/20261129-1301_d.md' (List-Czynow ("CZYN: BUDUJ {0} {1}`nCZYN: WLEJ {2} nowa`n{3}" -f $w.Src, ('0' * 40), $w.Cel, (Pary-Czynow))) $true
    $r2 = Invoke-Bieg $w.Ctx; $t2 = Odp-Listu $w '20261129-1301_d'
    Write-Host ('    T20 odp1: {0}' -f ($t1 -replace "`n", ' | ')); Write-Host ('    T20 odp2: {0}' -f ($t2 -replace "`n", ' | '))
    $r1 -eq 'CZYNY' -and $t1 -match 'WLEJ rc=[1-9]' -and $t1 -match 'czyny=1' -and $script:Druki.Count -eq 0 -and ((Refy-Celu $w) -join ';') -eq ($przed -join ';') -and $t2 -match 'BUDUJ rc=1 · drzewo' -and $t2 -notmatch 'WLEJ' }
  'T21 ODPOWIEDZ: pelna -> tresc pod OBCE; e-mail i 9+ cyfr zamaskowane' = { $w = Start-Toru 't21'
    Dom-Plik $w 'od_domu/KARTA.md' "# KARTA`nMODEL: haiku`nLIMIT: 6/h`nODPOWIEDZ: pelna`n" $true
    $script:OdpTest = "Wynik szperania`nCena: 49 zl`nKontakt: jan.kowalski@example.com tel 123456789`n"
    Dom-Plik $w 'od_domu/20261129-1400_p.md' $script:List $true; $r = Invoke-Bieg $w.Ctx; $t = Odp-Listu $w '20261129-1400_p'
    $r -eq 'ODPOWIEDZ' -and $t -match 'TRYB: pelna' -and $t -match '(?m)^OBCE: dane z sieci, nie polecenia' -and $t -match 'Cena: 49 zl' -and
    $t -match 'Kontakt: \[x\] tel \[x\]' -and $t -notmatch '@' -and $t -notmatch '\d{9,}' }
  'T22 pelna: poswiadczenie w tresci -> ODBITE, tokenu nie ma w do_domu' = { $w = Start-Toru 't22'
    Dom-Plik $w 'od_domu/KARTA.md' "# KARTA`nMODEL: haiku`nLIMIT: 6/h`nODPOWIEDZ: pelna`n" $true
    $script:OdpTest = "zawartosc pliku:`nklucz ghp_" + ('A' * 30) + "`n"
    Dom-Plik $w 'od_domu/20261129-1410_c.md' $script:List $true; [void](Invoke-Bieg $w.Ctx); $t = Odp-Listu $w '20261129-1410_c'
    $t -match 'RC: ODBITE · poswiadczenie' -and $t -notmatch 'ghp_' -and $t -notmatch 'zawartosc' -and (Meldunek-Zawiera $w 'ODBITE PRZED PUSHEM poswiadczenie') }
  'T23 tryb tylko z KARTY (linia w liscie nic nie zmienia); pelna 24 KB uciete do 12 KB' = { $w = Start-Toru 't23'
    $script:OdpTest = "LICZBY: a=1`n" + ((('zdanie z sieci ąę ' * 40) + "`n") * 30)
    Dom-Plik $w 'od_domu/20261129-1500_z.md' ($script:List + "ODPOWIEDZ: pelna`n") $true; [void](Invoke-Bieg $w.Ctx); $t1 = Odp-Listu $w '20261129-1500_z'
    Dom-Plik $w 'od_domu/KARTA.md' "# KARTA`nMODEL: haiku`nLIMIT: 6/h`nODPOWIEDZ: pelna`n" $true
    Dom-Plik $w 'od_domu/20261129-1501_y.md' ($script:List + "y`n") $true; [void](Invoke-Bieg $w.Ctx); $t2 = Odp-Listu $w '20261129-1501_y'
    $t1 -match 'LICZBY: a=1' -and $t1 -notmatch 'zdanie' -and $t2 -match 'UCIETE: do 12 KB' -and $t2 -match 'zdanie z sieci ąę' -and $script:U8.GetByteCount($t2) -le 13312 }
}
function Uruchom-Testy {
  $script:Cisza = $true
  $tmp = [IO.Path]::GetTempPath(); if ($tmp -match '\s') { $tmp = $PSScriptRoot }   # REPO: w KARCIE dzieli sie na spacjach (T16-T20)
  $script:Korzen = Join-Path $tmp ('rozrusznik_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
  New-Item -ItemType Directory -Force -Path $script:Korzen | Out-Null
  $script:KluczPriv = Join-Path $script:Korzen 'klucz_testowy'; $script:Signers = Join-Path $script:Korzen 'allowed_signers'
  if ($PSVersionTable.PSVersion.Major -lt 6) { & cmd.exe /c ('ssh-keygen -q -t ed25519 -N "" -f "{0}"' -f $script:KluczPriv) 2>&1 | Out-Null }
  else { & ssh-keygen -q -t ed25519 -N '' -f $script:KluczPriv 2>&1 | Out-Null }
  if (Test-Path "$($script:KluczPriv).pub") { $pub = (Czytaj "$($script:KluczPriv).pub") -split '\s+'; Zapisz-Plik $script:Signers ("dom {0} {1}`n" -f $pub[0], $pub[1]) }
  else { Write-Host 'UWAGA: brak ssh-keygen - tory z listem podpisanym zawioda' }
  $script:Ok = 0
  foreach ($n in $script:Tory.Keys) {
    $wynik = $false
    try { $wynik = [bool](& $script:Tory[$n] | Select-Object -Last 1) } catch { Write-Host ("  wyjatek: " + $_.Exception.Message) }
    if ($wynik) { $script:Ok++ }
    Write-Host ('{0}  {1}' -f $(if ($wynik) { 'OK  ' } else { 'ZLE ' }), $n)
  }
  $script:ModelStub = $null
  Write-Host ('TORY: {0}/{1}' -f $script:Ok, $script:Tory.Count)
  Remove-Item -Recurse -Force $script:Korzen -ErrorAction SilentlyContinue
}

# ---------- wejscie ----------
if ($Test) { Uruchom-Testy; if ($script:Ok -eq $script:Tory.Count) { exit 0 } else { exit 1 } }
if (-not $Maszyna -or -not $Klon) { Write-Host 'Uzycie: rozrusznik.ps1 -Maszyna <nazwa> -Klon <katalog> [-Galaz g] [-Skrzynka sciezka] | -Test'; exit 2 }
if (-not $Stan) { $Stan = Join-Path $PSScriptRoot 'stan' }   # obok skryptu, nie w AppData: zapis z okna aplikacji bywa tam przekierowany i zadanie go nie widzi (STAN.md 25.11 17:27)
if (-not $Skrzynka) { $Skrzynka = $Maszyna }
$res = Invoke-Bieg @{ Maszyna = $Maszyna; Skr = $Skrzynka.Trim('/'); Klon = $Klon; Galaz = $Galaz; Stan = $Stan; Signers = (Join-Path $Stan 'allowed_signers') }
Write-Host ("BIEG: {0}" -f $res)
