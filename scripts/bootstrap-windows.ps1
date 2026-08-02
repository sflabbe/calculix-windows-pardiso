param(
    [string]$MsysInstallDir = "C:\tools\msys64"
)

$ErrorActionPreference = "Stop"

function Test-Administrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

if (-not (Test-Administrator)) {
    throw "Abre PowerShell como Administrador y vuelve a ejecutar este script."
}

if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
    throw @"
Chocolatey no está instalado.
Instálalo usando la instrucción oficial de:
https://docs.chocolatey.org/en-us/choco/setup/
Después cierra y vuelve a abrir PowerShell como Administrador.
"@
}

Write-Host "Instalando/actualizando MSYS2..." -ForegroundColor Cyan
& choco upgrade msys2 -y --params "/InstallDir:$MsysInstallDir"
if ($LASTEXITCODE -notin @(0, 1605, 1614, 1641, 3010)) {
    throw "Chocolatey/MSYS2 terminó con código $LASTEXITCODE"
}

Write-Host "Instalando GitHub CLI para publicar el repositorio (opcional)..." -ForegroundColor Cyan
& choco upgrade gh -y
if ($LASTEXITCODE -notin @(0, 1605, 1614, 1641, 3010)) {
    Write-Warning "No se pudo instalar GitHub CLI. El build no depende de gh."
}

Write-Host @"

MSYS2 quedó instalado o actualizado.

SIGUIENTE:
1. Instala Intel oneAPI (oneMKL + oneTBB):
   https://www.intel.com/content/www/us/en/docs/oneapi-toolkit/installation-guide-windows/latest/install-intel-oneapi-toolkit.html
2. Abre la shell 'MSYS2 UCRT64'.
3. Desde el repositorio ejecuta:
   bash scripts/install-msys2-packages.sh
   export MKLROOT='/c/Program Files (x86)/Intel/oneAPI/mkl/latest'
   bash scripts/build-calculix-pardiso.sh
   bash scripts/smoke-test.sh
"@ -ForegroundColor Green
