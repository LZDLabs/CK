<#
.SYNOPSIS
  Instala a base de desenvolvimento no Windows 10/11 com winget.
.PARAMETER Android
  Também instala o Android Studio.
.PARAMETER DryRun
  Só mostra o que seria instalado.
.NOTES
  Status: NÃO TESTADO (o repositório foi construído em Linux). Rode primeiro com -DryRun.
#>
[CmdletBinding()]
param([switch]$Android, [switch]$DryRun)
$ErrorActionPreference = 'Stop'

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
  throw 'winget não encontrado. Instale "Instalador de Aplicativo" pela Microsoft Store.'
}
$packages = @(
  'Git.Git', 'Kitware.CMake', 'Ninja-build.Ninja', 'LLVM.LLVM',
  'OpenJS.NodeJS.LTS', 'Python.Python.3.13', 'EclipseAdoptium.Temurin.21.JDK'
)
if ($Android) { $packages += 'Google.AndroidStudio' }

foreach ($id in $packages) {
  if ($DryRun) { Write-Output "winget install --id $id --exact"; continue }
  winget install --id $id --exact --silent --accept-package-agreements --accept-source-agreements
  if ($LASTEXITCODE -ne 0) { Write-Warning "$id terminou com código $LASTEXITCODE (pode já estar instalado)" }
}

# MSVC e o Windows SDK são exigidos por mods Geode de Windows, mesmo usando clang-cl.
$vs = 'winget install --id Microsoft.VisualStudio.2022.BuildTools --exact --override "--passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"'
Write-Output "Para MSVC + Windows SDK, rode em um terminal de administrador:`n  $vs"
Write-Output 'Abra um terminal novo para atualizar o PATH e confira: cmake --version; clang --version; node --version'
