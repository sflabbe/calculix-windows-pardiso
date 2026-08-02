param(
    [string]$RepositoryName = "calculix-windows-pardiso",
    [ValidateSet("public", "private")]
    [string]$Visibility = "public"
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    throw "GitHub CLI (gh) no esta instalado. Instala con: choco install gh -y"
}

& gh auth status
if ($LASTEXITCODE -ne 0) {
    throw "Ejecuta primero: gh auth login"
}

& gh repo create $RepositoryName "--$Visibility" --source . --remote origin --push
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo crear/publicar el repositorio."
}

Write-Host "Repositorio publicado correctamente." -ForegroundColor Green
