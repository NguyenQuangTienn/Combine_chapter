# ======================================
# COMBINE HTML BY TIME - TOOL VERSION
# ======================================

function Pause {
    Write-Host
    Read-Host "Nhan Enter de tiep tuc"
}

function Remove-NumberPrefix {
    Write-Host "`nDang xoa 5 ky tu dau (0000_)..."

    Get-ChildItem -Filter *.html |
        Where-Object { $_.Name.Length -gt 5 } |
        ForEach-Object {
            $newName = $_.Name.Substring(5)
            Rename-Item $_ $newName
        }

    Write-Host "✅ Da xoa danh so 5 ky tu dau"
    Pause
}

Clear-Host
Write-Host "=== COMBINE HTML BY TIME ===`n"

$TargetDir = Read-Host "Nhap duong dan thu muc"
if (-not (Test-Path $TargetDir)) {
    Write-Host "❌ Thu muc khong ton tai"
    Pause
    exit
}

$Output = Read-Host "Nhap ten file output (mac dinh: full.html)"
if ([string]::IsNullOrWhiteSpace($Output)) {
    $Output = "full.html"
}

Set-Location $TargetDir

$files = Get-ChildItem -Filter *.html
if ($files.Count -eq 0) {
    Write-Host "❌ Khong tim thay file HTML nao"
    Pause
    exit
}

do {
    Clear-Host
    Write-Host "=== COMBINE HTML BY TIME ==="
    Write-Host "Thu muc : $TargetDir"
    Write-Host "So file : $($files.Count)"
    Write-Host "--------------------------------"
    Write-Host "1. Preview thu tu theo time"
    Write-Host "2. Rename theo time + danh so"
    Write-Host "3. Combine thanh 1 file"
    Write-Host "4. Rename + Combine"
    Write-Host "5. Xoa danh so 5 ky tu dau (0000_)"
    Write-Host "0. Thoat"
    Write-Host "--------------------------------"

    $choice = Read-Host "Chon chuc nang"

    switch ($choice) {

        "1" {
            Write-Host "`n[PREVIEW] Thu tu theo LastWriteTime:`n"
            Get-ChildItem -Filter *.html |
                Sort-Object LastWriteTime |
                Select-Object LastWriteTime, Name |
                Format-Table -AutoSize
            Pause
        }

        "2" {
            Write-Host "`nDang rename theo time..."
            $i = 0
            Get-ChildItem -Filter *.html |
                Sort-Object LastWriteTime |
                ForEach-Object {
                    $i++
                    Rename-Item $_ ("{0:D4}_{1}" -f $i, $_.Name)
                }
            Write-Host "✅ Rename hoan tat"
            Pause
        }

        "3" {
            Write-Host "`nDang combine..."
            Get-ChildItem -Filter *.html |
                Sort-Object Name |
                Get-Content |
                Set-Content $Output
            Write-Host "✅ Da tao file $Output"
            Pause
        }

        "4" {
            Write-Host "`n[1/2] Dang rename theo time..."
            $i = 0
            Get-ChildItem -Filter *.html |
                Sort-Object LastWriteTime |
                ForEach-Object {
                    $i++
                    Rename-Item $_ ("{0:D4}_{1}" -f $i, $_.Name)
                }

            Write-Host "[2/2] Dang combine..."
            Get-ChildItem -Filter *.html |
                Sort-Object Name |
                Get-Content |
                Set-Content $Output

            Write-Host "✅ Hoan tat. Tao file $Output"
            Pause
        }

        "5" {
            Remove-NumberPrefix
        }

        "0" {
            Write-Host "Thoat chuong trinh..."
        }

        default {
            Write-Host "❌ Lua chon khong hop le"
            Pause
        }
    }

} while ($choice -ne "0")
