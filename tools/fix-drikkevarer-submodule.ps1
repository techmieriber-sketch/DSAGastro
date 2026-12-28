# Gor drikkevarer til en almindelig mappe i Git (ikke submodule / [+] linje).
# Dobbeltklik denne fil ELLER i PowerShell fra repo-roden:
#   powershell -ExecutionPolicy Bypass -File tools\fix-drikkevarer-submodule.ps1

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $repoRoot

Write-Host "Repo: $repoRoot"

# 1) Skjult .git inde i drikkevarer = Git tror det er et eget repo
$drikGit = Join-Path $repoRoot "drikkevarer\.git"
if (Test-Path -LiteralPath $drikGit) {
  Remove-Item -LiteralPath $drikGit -Recurse -Force
  Write-Host "OK: Slettet drikkevarer\.git"
} else {
  Write-Host "Info: Ingen drikkevarer\.git (det er ogsa fint)"
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Write-Host ""
  Write-Host "FEJL: git.exe ikke fundet. Abn GitHub Desktop -> Repository -> Open in Git Bash"
  Write-Host " og kør: git rm --cached drikkevarer"
  exit 1
}

if (-not (Test-Path -LiteralPath (Join-Path $repoRoot ".git"))) {
  Write-Host ""
  Write-Host "FEJL: Denne mappe er ikke roden af et git-repo (.git mangler)."
  Write-Host " Kopier dette script til din rigtige DSAGas-mappe eller cd dertil og kør igen."
  exit 1
}

# 2) Fjern gitlink / submodule fra index (virker også hvis den kun er staged)
git rm --cached -f drikkevarer 2>&1 | Out-Host
if ($LASTEXITCODE -ne 0) {
  Write-Host "(git rm --cached kan sige fejl hvis drikkevarer ikke var i index - fortsæt alligevel)"
}

# 3) Hvis .gitmodules nævner drikkevarer: ret manuelt eller slet filen helt hvis den kun har den
$gitmodules = Join-Path $repoRoot ".gitmodules"
if (Test-Path -LiteralPath $gitmodules) {
  $raw = [IO.File]::ReadAllText($gitmodules)
  if ($raw -match "drikkevarer") {
    Write-Host ""
    Write-Host "ADVARSEL: .gitmodules nævner drikkevarer. Abn .gitmodules og slet [submodule \"drikkevarer\"] blokken,"
    Write-Host " eller spørg en kollega - ellers kan Git stadig være forvirret."
  }
}

# 4) Læg alle rigtige filer ind igen
git add drikkevarer/
Write-Host ""
Write-Host "Naeste skridt: Abn GitHub Desktop igen. Du skal nu se MANGE filer under drikkevarer (html, png, mp3)."
Write-Host " Commit dem og push."
Write-Host ""
git status --short drikkevarer 2>&1 | Select-Object -First 40
