# instalacje na Ramieniu 2 — 2/2: ChatGPT — ZAINSTALOWANY
- Co: ChatGPT (OpenAI.ChatGPT), wersja 26.1123.13983.0. Skąd: winget (źródło winget), MSIX z persistent.oaistatic.com; winget: „Successfully verified installer hash" (SHA256 z manifestu 6eda3462…c9ee1).
- Jak: komenda `winget install --id OpenAI.ChatGPT --exact --source winget …` wklejona przez twórcę w oknie PowerShell „jako administrator" (pierwsza próba z konta zwykłego: 0x80073d28).
- Sprawdzenie: `winget list --id OpenAI.ChatGPT --exact` -> 26.1123.13983.0; Get-AppxPackage: OpenAI.Codex 26.1123.13983.0 (PackageFamilyName OpenAI.Codex_2p2nqsd0c76g0); Start menu: wpis „ChatGPT" (AppID OpenAI.Codex_2p2nqsd0c76g0!App). Czyli to aplikacja Codex przemianowana na ChatGPT — zgodne ze stroną chatgpt.com/pl-PL/download.
- Zmiany w systemie: pakiet MSIX/Appx; PATH nietknięty (brak wpisu ChatGPT/OpenAI w PATH użytkownika), brak wpisu autostartu w HKCU Run. Logowania do aplikacji nie wykonywałem.
