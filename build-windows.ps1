# ============================================================
#  Minekube Launcher - one-click Windows build (PowerShell)
#  Spusteni (viz konec / instrukce): pravym -> "Run with PowerShell",
#  nebo v PowerShellu:  powershell -ExecutionPolicy Bypass -File .\build-windows.ps1
#  Pri prvnim spusteni doinstaluje nastroje pres winget a sestavi .exe.
#  Prvni build trva klidne 15-25 minut.
# ============================================================
$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot

function Have($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }

# ------------------------------------------------------------
#  Verify that this is a complete source checkout before setup.
#  A source archive missing the Tauri app, frontend, or Rust
#  workspace cannot produce an installer.
# ------------------------------------------------------------
$required = @(
    @{ Path = 'Cargo.toml'; Hint = 'root Rust workspace' },
    @{ Path = 'package.json'; Hint = 'root pnpm workspace package' },
    @{ Path = '.nvmrc'; Hint = 'Node.js version' },
    @{ Path = '.npmrc'; Hint = 'package manager configuration' },
    @{ Path = 'pnpm-workspace.yaml'; Hint = 'pnpm workspace configuration' },
    @{ Path = 'pnpm-lock.yaml'; Hint = 'pnpm lockfile' },
    @{ Path = 'turbo.jsonc'; Hint = 'frontend build graph' },
    @{ Path = 'rust-toolchain.toml'; Hint = 'Rust toolchain version' },
    @{ Path = '.cargo\config.toml'; Hint = 'Windows linker configuration' },
    @{ Path = 'apps\app\package.json'; Hint = 'Tauri CLI workspace package' },
    @{ Path = 'apps\app\.cargo\config.toml'; Hint = 'Tauri app Cargo environment' },
    @{ Path = 'apps\app\Cargo.toml'; Hint = 'Tauri app manifest' },
    @{ Path = 'apps\app\build.rs'; Hint = 'Tauri app build script' },
    @{ Path = 'apps\app\tauri.conf.json'; Hint = 'Tauri bundle configuration' },
    @{ Path = 'apps\app\src\main.rs'; Hint = 'Tauri application source' },
    @{ Path = 'apps\app\icons\icon.ico'; Hint = 'Windows application icon' },
    @{ Path = 'apps\app\nsis\hooks.nsi'; Hint = 'NSIS installer hooks' },
    @{ Path = 'apps\app-frontend\package.json'; Hint = 'frontend workspace package' },
    @{ Path = 'apps\app-frontend\index.html'; Hint = 'frontend HTML entrypoint' },
    @{ Path = 'apps\app-frontend\vite.config.ts'; Hint = 'frontend build configuration' },
    @{ Path = 'apps\app-frontend\src\App.vue'; Hint = 'launcher frontend source' },
    @{ Path = 'scripts\run.mjs'; Hint = 'root build task runner' },
    @{ Path = 'scripts\coverage-i18n.ts'; Hint = 'frontend build coverage task' },
    @{ Path = 'scripts\i18n-icu-contract.ts'; Hint = 'frontend coverage dependency' },
    @{ Path = 'packages\app-lib\build.rs'; Hint = 'backend build script' },
    @{ Path = 'packages\app-lib\.env.prod'; Hint = 'production build environment' },
    @{ Path = 'packages\app-lib\java\gradlew.bat'; Hint = 'Windows Gradle wrapper' },
    @{ Path = 'packages\app-lib\java\gradle\wrapper\gradle-wrapper.jar'; Hint = 'Gradle wrapper JAR' },
    @{ Path = 'packages\app-lib\java\gradle\wrapper\gradle-wrapper.properties'; Hint = 'Gradle wrapper configuration' },
    @{ Path = 'packages\app-lib\src\state\friends.rs'; Hint = 'friends state module' },
    @{ Path = 'packages\app-lib\src\state\process.rs'; Hint = 'process state module' }
)
$missing = @($required | Where-Object { -not (Test-Path (Join-Path $PSScriptRoot $_.Path)) })

$friends = Join-Path $PSScriptRoot 'packages\app-lib\src\state\friends.rs'
$process = Join-Path $PSScriptRoot 'packages\app-lib\src\state\process.rs'
if ((Test-Path $friends) -and -not (Select-String -Path $friends -SimpleMatch -Pattern 'use crate::state::TunnelSocket;' -Quiet)) {
    $missing += @{ Path = 'packages\app-lib\src\state\friends.rs'
                   Hint = 'import TunnelSocket (chybi ve starych zdrojich)' }
}
if ((Test-Path $process) -and -not (Select-String -Path $process -SimpleMatch -Pattern 'use crate::event::ProcessPayloadType;' -Quiet)) {
    $missing += @{ Path = 'packages\app-lib\src\state\process.rs'
                   Hint = 'import ProcessPayloadType (chybi ve starych zdrojich)' }
}

if ($missing.Count -gt 0) {
    Write-Host "`nNeuplne zdrojove soubory Minekube Launcheru - build nelze spustit:" -ForegroundColor Red
    foreach ($item in $missing) {
        Write-Host ("  - " + $item.Path + "  (" + $item.Hint + ")") -ForegroundColor Yellow
    }
    Write-Host "`nStahni cely zdrojovy ZIP z GitHubu (nejen build skripty)" -ForegroundColor Red
    Write-Host "a rozbal ho do NOVE prazdne slozky. Pak spust build-windows.bat." -ForegroundColor Red
    Read-Host "Enter pro konec"
    exit 1
}
$sourceVersion = (Get-Content 'apps\app-frontend\package.json' -Raw | ConvertFrom-Json).version
Write-Host "  zdroje: verze $sourceVersion"

Write-Host "`n=== [1/6] Kontrola winget ===" -ForegroundColor Cyan
if (-not (Have 'winget')) {
    Write-Host "winget nenalezen. Nainstaluj 'App Installer' z Microsoft Store a spust skript znovu." -ForegroundColor Red
    Read-Host "Enter pro konec"; exit 1
}

Write-Host "`n=== [2/6] Instalace nastroju (preskoci se, co uz mas) ===" -ForegroundColor Cyan
$common = '--accept-source-agreements','--accept-package-agreements','--silent'
winget install -e --id Rustlang.Rustup @common
winget install -e --id Git.Git @common
winget install -e --id OpenJS.NodeJS @common
winget install -e --id EclipseAdoptium.Temurin.17.JDK @common
winget install -e --id Microsoft.EdgeWebView2Runtime @common
Write-Host "  - Visual Studio C++ Build Tools (nutne pro kompilaci)..."
winget install -e --id Microsoft.VisualStudio.2022.BuildTools `
    --accept-source-agreements --accept-package-agreements `
    --override "--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"

Write-Host "`n=== [3/6] Nastaveni cest k nastrojum ===" -ForegroundColor Cyan
$env:Path = "$env:USERPROFILE\.cargo\bin;$env:ProgramFiles\nodejs;$env:Path"
$gitCmd = Join-Path $env:ProgramFiles 'Git\cmd'
if (Test-Path $gitCmd) { $env:Path = "$gitCmd;$env:Path" }
$jdk = Get-ChildItem "$env:ProgramFiles\Eclipse Adoptium" -Directory -Filter 'jdk-17*' -ErrorAction SilentlyContinue |
        Select-Object -First 1
if ($jdk) { $env:JAVA_HOME = $jdk.FullName }
if ($env:JAVA_HOME) { $env:Path = "$env:JAVA_HOME\bin;$env:Path" }

if (-not (Have 'cargo')) { Write-Host "Rust/cargo neni na PATH. Restartuj PC a spust skript znovu." -ForegroundColor Red; Read-Host; exit 1 }
if (-not (Have 'git'))   { Write-Host "Git neni na PATH. Nainstaluj Git for Windows nebo restartuj PC a spust skript znovu." -ForegroundColor Red; Read-Host; exit 1 }
if (-not (Have 'node'))  { Write-Host "Node.js neni na PATH. Restartuj PC a spust skript znovu." -ForegroundColor Red; Read-Host; exit 1 }
if (-not (Have 'java'))  { Write-Host "JDK 17 neni na PATH. Zkontroluj instalaci Temurin 17 a spust skript znovu." -ForegroundColor Red; Read-Host; exit 1 }
Write-Host "  cargo: $(cargo --version)"
Write-Host "  git:   $(git --version)"
Write-Host "  node:  $(node --version)"
if ($env:JAVA_HOME) { Write-Host "  java:  $env:JAVA_HOME" } else { Write-Host "  java:  using executable found on PATH" }

Write-Host "`n=== [4/6] Priprava prostredi (.env) a pnpm ===" -ForegroundColor Cyan
Copy-Item 'packages\app-lib\.env.prod' 'packages\app-lib\.env' -Force
$env:SQLX_OFFLINE = 'true'
# pnpm via npm (recent Node no longer bundles corepack)
$env:Path = "$env:APPDATA\npm;$env:Path"
if (-not (Have 'pnpm')) { npm install -g pnpm@10.33.2 }

Write-Host "`n=== [5/6] Instalace zavislosti (pnpm install) ===" -ForegroundColor Cyan
pnpm install
if ($LASTEXITCODE -ne 0) { Write-Host "pnpm install selhal." -ForegroundColor Red; Read-Host; exit 1 }

Write-Host "`n=== [6/6] Sestaveni Minekube Launcheru (muze trvat) ===" -ForegroundColor Cyan
pnpm --filter=@modrinth/app run tauri build --bundles nsis
if ($LASTEXITCODE -ne 0) { Write-Host "Build selhal - viz vypis vyse." -ForegroundColor Red; Read-Host; exit 1 }

$out = Join-Path $PSScriptRoot 'target\release\bundle\nsis'
Write-Host "`n============================================================" -ForegroundColor Green
Write-Host "  HOTOVO! Instalator najdes zde:" -ForegroundColor Green
Write-Host "  $out" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
if (Test-Path $out) { Start-Process $out }
Read-Host "Enter pro konec"
