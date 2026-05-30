# ======================================
# COMBINE HTML BY TIME - VER002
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

function Check-MissingChapters {
    Write-Host "`n[CHECK] Dang kiem tra cac chuong bi thieu..."

    $start = Read-Host "Nhap so chuong bat dau"
    $end   = Read-Host "Nhap so chuong ket thuc"

    $start = [int]$start
    $end   = [int]$end

    $files = Get-ChildItem -Filter *.html | Sort-Object Name
    $numbers = @()

    foreach ($f in $files) {
        if ($f.BaseName -match 'Chương\s*(\d+)') {
            $numbers += [int]$matches[1]
        }
        elseif ($f.BaseName -match '^(\d{4})_') {
            $numbers += [int]$matches[1]
        }
    }

    if ($numbers.Count -eq 0) {
        Write-Host "⚠️ Khong tim thay pattern so chuong trong ten file"
    } else {
        $numbers = $numbers | Sort-Object
        Write-Host "📖 Danh sach chuong hien co: $($numbers -join ', ')"

        $missing = ($start..$end) | Where-Object { $_ -notin $numbers }

        if ($missing) {
            Write-Host "❌ Thieu cac chuong trong khoang [$start..$end]: $($missing -join ', ')"
        } else {
            Write-Host "✅ Khong thieu chuong nao trong khoang [$start..$end]"
        }
    }
    Pause
}

function Reindex-ByChapter {
    Write-Host "`n[REINDEX] Dang cap nhat lai LastWriteTime theo so chuong..."

    $files = Get-ChildItem -Filter *.html | Sort-Object Name
    $chapterFiles = @()

    foreach ($f in $files) {
        $chapterNum = $null
        if ($f.BaseName -match 'Chương\s*(\d+)') {
            $chapterNum = [int]$matches[1]
        }
        elseif ($f.BaseName -match '^(\d{4})_') {
            $chapterNum = [int]$matches[1]
        }

        if ($chapterNum) {
            $chapterFiles += [PSCustomObject]@{
                File = $f
                Chapter = $chapterNum
            }
        }
    }

    if ($chapterFiles.Count -eq 0) {
        Write-Host "⚠️ Khong tim thay pattern chuong trong ten file"
        Pause
        return
    }

    # Sort theo số chương
    $chapterFiles = $chapterFiles | Sort-Object Chapter

    # Gán lại LastWriteTime theo thứ tự chương
    $baseTime = Get-Date
    $i = 0
    foreach ($cf in $chapterFiles) {
        $i++
        $newTime = $baseTime.AddMinutes($i)
        (Get-Item $cf.File.FullName).LastWriteTime = $newTime
    }

    Write-Host "✅ Da cap nhat lai LastWriteTime cho $i file theo thu tu chuong"
    Pause
}

function Export-ToCSV {
    param([string]$OutputFile = "chapter_list.csv")

    Write-Host "`n[EXPORT] Dang xuat danh sach file ra CSV..."

    Get-ChildItem -Filter *.html |
        Sort-Object LastWriteTime |
        Select-Object LastWriteTime, Name |
        Export-Csv -Path $OutputFile -NoTypeInformation -Encoding UTF8

    Write-Host "✅ Da tao file $OutputFile (mo bang Excel de xem)"
    Pause
}

Clear-Host
Write-Host "=== COMBINE HTML BY TIME (Ver004) ===`n"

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
    Write-Host "=== COMBINE HTML BY TIME (Ver004) ==="
    Write-Host "Thu muc : $TargetDir"
    Write-Host "So file : $($files.Count)"
    Write-Host "--------------------------------"
    Write-Host "1. Preview thu tu theo time"
    Write-Host "2. Rename theo time + danh so"
    Write-Host "3. Combine thanh 1 file"
    Write-Host "4. Rename + Combine"
    Write-Host "5. Xoa danh so 5 ky tu dau (0000_)"
    Write-Host "6. Kiem tra chuong bi thieu (nhap khoang)"
    Write-Host "7. Reindex theo chuong (reset LastWriteTime)"
    Write-Host "8. Export danh sach ra CSV"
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
        "6" {
            Check-MissingChapters
        }
        "7" {
            Reindex-ByChapter
        }
        "8" {
            Export-ToCSV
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