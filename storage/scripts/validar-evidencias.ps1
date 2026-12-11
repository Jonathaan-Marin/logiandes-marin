param(
    [string]$Ruta = "C:\LogiAndes\Evidencias\Tarea4"
)

$ErrorActionPreference = "Stop"

$Controles = @(
    @{
        Archivo = "Validacion_Final_Original_Tarea4.csv"
        Total = 1431
    }
    @{
        Archivo = "Validacion_SSE_KMS_Nuevos_Backups_Tarea4.csv"
        Total = 2601
    }
    @{
        Archivo = "Validacion_IAM_Operativo_Corregida_Tarea4.csv"
        Total = 10
    }
)

foreach ($Control in $Controles) {

    $Archivo = Join-Path $Ruta $Control.Archivo

    if (-not (Test-Path $Archivo)) {
        throw "Evidencia no encontrada: $Archivo"
    }

    $Datos = @(Import-Csv $Archivo)

    $Correctos = @(
        $Datos | Where-Object { $_.Estado -eq "OK" }
    ).Count

    if (
        $Datos.Count -ne $Control.Total -or
        $Correctos -ne $Control.Total
    ) {
        throw "Validacion incorrecta: $Archivo"
    }

    Write-Host "[OK] $($Control.Archivo): $Correctos/$($Control.Total)"
}

Write-Host "EVIDENCIAS LOCALES VALIDADAS"
