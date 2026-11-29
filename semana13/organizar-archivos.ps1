
<#
.SYNOPSIS
Organiza archivos locales por extension y exporta un resumen.

.DESCRIPTION
Genera 50 archivos de prueba en mezcla/, los clasifica en organized/
segun su extension y escribe un resumen por categoria en resumen.csv.

Autor: Caleb Rodriguez
Fecha: 2026-02-15
Uso: pwsh ./organizar-archivos.ps1 [-WhatIf]
#>

[CmdletBinding(SupportsShouldProcess)]
param ()

Set-StrictMode -Version Latest

# Rutas relativas al propio script
$Base = $PSScriptRoot
$Mezcla = Join-Path $Base "mezcla"
$Dest = Join-Path $Base "organized"

# Se parte de cero en cada ejecucion
if (Test-Path $Mezcla) {
    Remove-Item $Mezcla -Recurse -Force
}

New-Item -ItemType Directory -Path $Mezcla | Out-Null

# Generar 50 archivos: 10 de cada extension
1..10 | ForEach-Object {
    New-Item -ItemType File -Path "$Mezcla/script$_.sh" -Value "# script $_" -Force | Out-Null
    New-Item -ItemType File -Path "$Mezcla/nota$_.txt" -Value "nota $_" -Force | Out-Null
    New-Item -ItemType File -Path "$Mezcla/foto$_.jpg" -Value "jpg $_" -Force | Out-Null
    New-Item -ItemType File -Path "$Mezcla/evento$_.log" -Value "log $_" -Force | Out-Null
    New-Item -ItemType File -Path "$Mezcla/doc$_.md" -Value "# doc $_" -Force | Out-Null
}

Write-Output "Archivos generados: $((Get-ChildItem $Mezcla).Count)"

# Carpetas de destino, una por categoria
New-Item -ItemType Directory -Force -Path @(
    (Join-Path $Dest "scripts")
    (Join-Path $Dest "documentos")
    (Join-Path $Dest "imagenes")
    (Join-Path $Dest "registros")
    (Join-Path $Dest "otros")
) | Out-Null

# Clasificar archivos por extension
Get-ChildItem $Mezcla -File | Group-Object Extension | ForEach-Object {

    $ext = $_.Name

    $destino = switch ($ext) {
        ".sh"  { Join-Path $Dest "scripts" }
        ".txt" { Join-Path $Dest "documentos" }
        ".md"  { Join-Path $Dest "documentos" }
        ".jpg" { Join-Path $Dest "imagenes" }
        ".png" { Join-Path $Dest "imagenes" }
        ".log" { Join-Path $Dest "registros" }
        default { Join-Path $Dest "otros" }
    }

    if ($PSCmdlet.ShouldProcess("$($_.Count) archivo(s) $ext", "Mover a $destino")) {
        $_.Group | Move-Item -Destination $destino
    }
}

# Resumen por categoria
if ($PSCmdlet.ShouldProcess("resumen.csv", "Exportar resumen")) {

    $resumen = Get-ChildItem $Dest -Directory | Select-Object `
        @{Name = 'Categoria'; Expression = { $_.Name }},
        @{Name = 'Cantidad'; Expression = {
            (Get-ChildItem $_.FullName -File | Measure-Object).Count
        }},
        @{Name = 'Bytes'; Expression = {
            (Get-ChildItem $_.FullName -File | Measure-Object Length -Sum).Sum
        }}

    $resumen | Export-Csv -Path (Join-Path $Base "resumen.csv") -NoTypeInformation

    $resumen | Format-Table -AutoSize | Out-String | Write-Output

    Write-Output "Resumen escrito en resumen.csv"
}
