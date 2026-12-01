<#
 instaluj.ps1 - jedna instalacja rozrusznika na maszynie; ponowne uruchomienie = aktualizacja (idempotentny).
 PowerShell 5.1. Uruchamia go okno-most maszyny ze swojego klonu KRONOS (po pull), na zgode twórcy w tym oknie:
   powershell -NoProfile -ExecutionPolicy Bypass -File narzedzia\rozruszniki\instaluj.ps1 -Maszyna pracownia -OdciskDomu SHA256:...
 Robi: sprawdza git/claude/ssh-keygen -> rozrusznik.ps1 -Test na ZRODLE (obok instaluj) -> TYLKO przy komplecie torow
       kopiuje skrypt poza klon (sha256) -> klon skrzynki -> stan + allowed_signers -> Harmonogram + jeden bieg (tetno).
       Test przed kopia (zl91 §11, 01.12): dawniej kopia szla przed -Test, wiec przy oblanych torach zadanie
       biegalo juz z nowej, oblanej kopii. Teraz przy porazce kopia w -Dom zostaje nietknieta.
 -Test: tory samej bramki na atrapach w katalogu tymczasowym (bez Harmonogramu, klonu i kluczy) -> 'TORY: n/n', rc 0/1.
 Nie robi (raz reka twórcy): logowanie claude, klucze i hasla, instalacja programow.
#>
param([ValidateSet('ramie1', 'ramie2', 'pracownia')][string]$Maszyna, [string]$OdciskDomu, [string]$KluczDomu,
      [string]$Dom = 'C:\KRONOS_rozrusznik', [switch]$Test)
$ErrorActionPreference = 'Continue'   # PS 5.1: przy Stop stderr gita z 2>&1 rzuca wyjatek
$U8 = New-Object System.Text.UTF8Encoding($false)
$P = @{   # profil maszyny: repo skrzynki, galaz, prefiks skrzynki
  ramie1    = @{ Url = 'https://github.com/nowespojrzenie/HEXAGRAM_FLOW.git'; Galaz = 'eksperyment/przeplyw'; Skr = 'ramie1' }
  ramie2    = @{ Url = 'https://github.com/nowespojrzenie/HEXAGRAM_FLOW.git'; Galaz = 'eksperyment/przeplyw'; Skr = 'ramie2' }
  pracownia = @{ Url = 'https://github.com/nowespojrzenie/KRONOS.git';        Galaz = 'prywatna';             Skr = 'kanon/skrzynki/pracownia' }
}[$Maszyna]
function Krok([string]$t) { Write-Host ('[{0}] {1}' -f (Get-Date -Format 'HH:mm:ss'), $t) }
function Stop-Tu([string]$t) { Write-Host "STOP: $t"; exit 1 }
function Tory-Z($wy) {   # ostatnia linia TORY; wartosc do zmiennej PRZED -match (lekcja zl91 krok B: $Matches nadpisywane)
  $v = "$(@($wy | Where-Object { "$_" -match '^\s*TORY: \d+/\d+\s*$' })[-1])".Trim()
  if ($v -match '^TORY: (\d+)/(\d+)$' -and $Matches[1] -eq $Matches[2]) { @{ ok = $true; t = $v } } else { @{ ok = $false; t = $v } }
}
function Bramka([string]$zr, [string]$cel) {   # -Test zrodla w osobnym procesie; kopia do $cel TYLKO przy komplecie i rc 0
  $wy = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $zr -Test 2>&1 | ForEach-Object { "$_" }); $rc = $LASTEXITCODE
  $wy | ForEach-Object { Write-Host "  $_" }
  $tr = Tory-Z $wy
  if ($rc -ne 0 -or -not $tr.ok) { return @{ ok = $false; t = $tr.t; co = "tory niekompletne ('$($tr.t)', rc $rc) - kopia w domu NIETKNIETA" } }
  $h = (Get-FileHash $zr -Algorithm SHA256).Hash
  if ((Test-Path $cel) -and (Get-FileHash $cel -Algorithm SHA256).Hash -eq $h) { $co = 'skrypt bez zmian' } else { Copy-Item $zr $cel -Force; $co = 'skrypt skopiowany' }
  @{ ok = $true; t = $tr.t; h = $h; co = "$co ($($h.Substring(0, 8)))" }
}

if ($Test) {   # tory bramki: atrapy rozrusznika w katalogu tymczasowym; nic poza nim
  $k = Join-Path ([IO.Path]::GetTempPath()) ('instaluj_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8)); New-Item -ItemType Directory -Force -Path $k | Out-Null
  function Atrapa([string]$n, [string]$tresc) { $f = Join-Path $k $n; [IO.File]::WriteAllText($f, $tresc, $U8); $f }
  $zla = Atrapa 'zla.ps1' "Write-Output 'TORY: 1/2'; exit 1"
  $zla0 = Atrapa 'zla0.ps1' "Write-Output 'TORY: 1/2'; exit 0"
  $bez = Atrapa 'bez.ps1' "Write-Output 'nic'; exit 0"
  $dobra = Atrapa 'dobra.ps1' "Write-Output '  TORY: 2/2'; exit 0"
  $cel = Join-Path $k 'dom_rozrusznik.ps1'
  function Hc { if (Test-Path $cel) { (Get-FileHash $cel -Algorithm SHA256).Hash } else { 'BRAK' } }
  $T = [ordered]@{}
  $b = Bramka $zla $cel;  $T['I1 oblane (rc 1) i brak kopii: kopia nie powstaje'] = (-not $b.ok) -and ((Hc) -eq 'BRAK')
  [IO.File]::WriteAllText($cel, 'stara', $U8); $st = Hc
  $b = Bramka $zla0 $cel; $T['I2 rc 0, ale 1/2: stara kopia nietknieta'] = (-not $b.ok) -and ((Hc) -eq $st)
  $b = Bramka $bez $cel;  $T['I3 brak linii TORY: stara kopia nietknieta'] = (-not $b.ok) -and ((Hc) -eq $st)
  $b = Bramka $dobra $cel; $T['I4 komplet: kopia = zrodlo'] = $b.ok -and ((Hc) -eq (Get-FileHash $dobra -Algorithm SHA256).Hash) -and ($b.co -like 'skrypt skopiowany*')
  $b = Bramka $dobra $cel; $T['I5 ponownie: bez zmian'] = $b.ok -and ($b.co -like 'skrypt bez zmian*')
  $ok = 0; foreach ($n in $T.Keys) { if ($T[$n]) { $ok++; Write-Host "OK   $n" } else { Write-Host "ZLE  $n" } }
  Remove-Item $k -Recurse -Force -ErrorAction SilentlyContinue
  Write-Host ('TORY: {0}/{1}' -f $ok, $T.Count); if ($ok -eq $T.Count) { exit 0 } else { exit 1 }
}
if (-not $Maszyna) { Stop-Tu 'podaj -Maszyna ramie1|ramie2|pracownia' }
if (-not $OdciskDomu -and -not $KluczDomu) { Stop-Tu 'podaj -OdciskDomu SHA256:... (odcisk klucza podpisu domu) albo -KluczDomu "ssh-ed25519 AAAA..."' }

# 1. narzedzia (nic nie instaluje)
$git = Get-Command git.exe -ErrorAction SilentlyContinue
if (-not $git) { Stop-Tu 'brak git - instalacja Git for Windows: reka twórcy' }
$ssh = Get-Command ssh-keygen.exe -ErrorAction SilentlyContinue
if (-not $ssh) { $k = Join-Path (Split-Path (Split-Path $git.Source)) 'usr\bin'; if (Test-Path "$k\ssh-keygen.exe") { $env:PATH = "$k;$env:PATH" } else { Stop-Tu 'brak ssh-keygen (Git for Windows usr\bin)' } }
$lb = Join-Path $env:USERPROFILE '.local\bin'   # PATH bywa bez .local\bin (Ramie 2, 30.11); rozrusznik ma te sama rezerwe
if (-not @(Get-Command claude.exe, claude.cmd -CommandType Application -ErrorAction SilentlyContinue).Count -and (Test-Path (Join-Path $lb 'claude.exe'))) { $env:PATH = "$lb;$env:PATH"; Krok "claude spoza PATH: $lb" }
if (-not @(Get-Command claude.exe, claude.cmd -CommandType Application -ErrorAction SilentlyContinue).Count) { Stop-Tu 'brak claude w PATH - instalacja i logowanie: reka twórcy' }
Krok 'narzedzia: git, ssh-keygen, claude - sa'

# 2. tory ZRODLA, potem skrypt poza klonem (sha256: ten sam = bez zmian, inny = aktualizacja); bez kompletu nic nie kopiuje i nie rejestruje
$zr = Join-Path $PSScriptRoot 'rozrusznik.ps1'; $cel = Join-Path $Dom 'rozrusznik.ps1'
New-Item -ItemType Directory -Force -Path $Dom | Out-Null
$b = Bramka $zr $cel
if (-not $b.ok) { Stop-Tu "$($b.co) - zadanie NIE zarejestrowane; wynik do meldunku okna" }
$tory = $b.t; $h = $b.h; Krok "$tory · $($b.co)"

# 3. klon skrzynki (osobny, czysty; istniejacy zostaje)
$klon = Join-Path $Dom 'klon'
if (-not (Test-Path (Join-Path $klon '.git'))) {
  & git clone -q --single-branch -b $P.Galaz $P.Url $klon; if ($LASTEXITCODE) { Stop-Tu "klon $($P.Url) rc=$LASTEXITCODE (poswiadczenia: reka twórcy)" }
  Krok "klon: $klon"
} else { & git -C $klon fetch -q origin $P.Galaz; Krok "klon jest: $klon (fetch rc=$LASTEXITCODE)" }

# 4. stan + allowed_signers poza klonem
$stan = Join-Path $Dom 'stan'; New-Item -ItemType Directory -Force -Path $stan | Out-Null
if (-not $KluczDomu) {   # klucz z podpisu najnowszego commita domu, ktorego odcisk = przypiety -OdciskDomu
  foreach ($c in @(& git -C $klon log -n 200 --format=%H "origin/$($P.Galaz)")) {
    $raw = (& git -C $klon cat-file commit $c) -join "`n"
    if ($raw -notmatch '(?s)-----BEGIN SSH SIGNATURE-----(.*?)-----END SSH SIGNATURE-----') { continue }
    $b = [Convert]::FromBase64String(($Matches[1] -replace '[\s]', ''))           # SSHSIG | u32 wersja | string klucz
    $n = ([int]$b[10] -shl 24) -bor ([int]$b[11] -shl 16) -bor ([int]$b[12] -shl 8) -bor [int]$b[13]
    $blob = $b[14..(13 + $n)]
    $fp = 'SHA256:' + [Convert]::ToBase64String([Security.Cryptography.SHA256]::Create().ComputeHash([byte[]]$blob)).TrimEnd('=')
    if ($fp -ne $OdciskDomu) { continue }
    $tl = ([int]$blob[2] -shl 8) -bor [int]$blob[3]
    $KluczDomu = '{0} {1}' -f $U8.GetString([byte[]]$blob[4..(3 + $tl)]), [Convert]::ToBase64String([byte[]]$blob); Krok "klucz domu z commita $($c.Substring(0,8))"; break
  }
  if (-not $KluczDomu) { Stop-Tu "zaden z 200 commitow nie ma podpisu z odciskiem $OdciskDomu" }
}
[IO.File]::WriteAllText((Join-Path $stan 'allowed_signers'), "dom $KluczDomu`n", $U8); Krok 'allowed_signers zapisany'

# 5. Harmonogram: przy logowaniu, co 2 min, jedna instancja, limit 20 min; -Force = aktualizacja
$arg = '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "{0}" -Maszyna {1} -Klon "{2}" -Galaz {3} -Skrzynka {4}' -f $cel, $Maszyna, $klon, $P.Galaz, $P.Skr
# conhost --headless: bieg bez okna konsoli (samo -WindowStyle Hidden miga oknem co bieg - slowo tworcy 25.11)
$a = New-ScheduledTaskAction -Execute 'conhost.exe' -Argument ('--headless powershell.exe ' + $arg)
$t = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$t.Repetition = (New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 2)).Repetition
# pomiar 25.11 (do_domu/DIAGNOZA.md): powtarzanie przy samym AtLogOn rusza dopiero po logowaniu - drugi wyzwalacz startuje od razu
$t = @($t, (New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 2)))
$s = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 20)
Register-ScheduledTask -TaskName KRONOS_rozrusznik -Action $a -Trigger $t -Settings $s -Force | Out-Null
Start-ScheduledTask -TaskName KRONOS_rozrusznik
Krok "ZAINSTALOWANY: $Maszyna · $tory · skrypt $($h.Substring(0,8)) · tetno w $($P.Skr)/do_domu/TETNO.md w ciagu 2 min"
