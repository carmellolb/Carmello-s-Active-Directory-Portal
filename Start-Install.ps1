
$Components = Join-Path $PSScriptRoot "components"
$Output = Join-Path $PSScriptRoot "ADPortal_Installer.exe"

Write-Host "ADPortal Installer Builder" -ForegroundColor Cyan
Write-Host "Checking installer components..."
Write-Host ""

# Check that all 12 parts exist
$Parts = foreach ($i in 1..12) {
    $Part = Join-Path $Components ("ADPortal_Installer.exe.{0:D3}" -f $i)

    if (-not (Test-Path -LiteralPath $Part -PathType Leaf)) {
        Write-Host "Missing file: $Part" -ForegroundColor Red
        Read-Host "Press Enter to exit"
        exit 1
    }

    $Part
}

# Combine the split files
try {
    $OutputStream = [System.IO.File]::Create($Output)

    try {
        foreach ($Part in $Parts) {
            Write-Host "Combining $(Split-Path $Part -Leaf)..." -ForegroundColor Cyan

            $InputStream = [System.IO.File]::OpenRead($Part)

            try {
                $InputStream.CopyTo($OutputStream)
            }
            finally {
                $InputStream.Dispose()
            }
        }
    }
    finally {
        $OutputStream.Dispose()
    }

    Write-Host ""
    Write-Host "Installer successfully rebuilt!" -ForegroundColor Green
    Write-Host "Location: $Output"
}
catch {
    Write-Host "Failed to combine installer: $_" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Launch the installer as administrator
try {
    Write-Host "Launching ADPortal Installer..." -ForegroundColor Cyan

    Start-Process -FilePath $Output -WorkingDirectory $PSScriptRoot -Verb RunAs -ErrorAction Stop
}
catch {
    Write-Host "Failed to launch installer: $_" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

exit 0