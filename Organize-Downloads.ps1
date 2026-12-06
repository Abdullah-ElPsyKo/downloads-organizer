param(
    [string]$DownloadsPath = "$env:USERPROFILE\Downloads",
    [ValidateRange(0, 525600)][int]$MinimumAgeMinutes = 10,
    [switch]$Apply
)

$ErrorActionPreference = 'Stop'

# Edit categories here. Unknown file types go to Other.
$Categories = [ordered]@{
    Documents = @('.pdf', '.doc', '.docx', '.txt', '.rtf', '.xls', '.xlsx', '.csv', '.ppt', '.pptx', '.odt', '.ods', '.odp')
    Images = @('.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp', '.svg', '.heic', '.tif', '.tiff', '.raw')
    Videos = @('.mp4', '.mkv', '.avi', '.mov', '.wmv', '.webm', '.m4v')
    Audio = @('.mp3', '.wav', '.flac', '.aac', '.ogg', '.m4a', '.wma')
    Archives = @('.zip', '.rar', '.7z', '.tar', '.gz', '.bz2', '.xz')
    Installers = @('.exe', '.msi', '.msix', '.appx', '.msixbundle', '.appxbundle')
    ISO = @('.iso')
    Torrents = @('.torrent')
}
$Incomplete = @('.crdownload', '.part', '.partial', '.tmp', '.download', '.!ut', '.!qb', '.aria2')
$Cutoff = (Get-Date).AddMinutes(-$MinimumAgeMinutes)

if (-not (Test-Path -LiteralPath $DownloadsPath -PathType Container)) {
    throw "Folder does not exist: $DownloadsPath"
}
$DownloadsPath = (Resolve-Path -LiteralPath $DownloadsPath).ProviderPath
if ($DownloadsPath.TrimEnd('\') -eq $PSScriptRoot.TrimEnd('\')) {
    throw 'Keep this script outside the folder you organize.'
}

# No -Recurse: leave subfolders alone. Hidden files are skipped too.
foreach ($File in (Get-ChildItem -LiteralPath $DownloadsPath -File)) {
    if ($File.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
    if ($File.Extension -in $Incomplete) { continue }
    if (Test-Path -LiteralPath ($File.FullName + '.aria2')) { continue }
    if ($File.LastWriteTime -gt $Cutoff -or $File.CreationTime -gt $Cutoff) { continue }

    $Folder = 'Other'
    foreach ($Category in $Categories.Keys) {
        if ($File.Extension -in $Categories[$Category]) {
            $Folder = $Category
            break
        }
    }

    try {
        $TargetFolder = Join-Path $DownloadsPath $Folder
        if (Test-Path -LiteralPath $TargetFolder) {
            if ((Get-Item -LiteralPath $TargetFolder -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Destination folder is a link: $TargetFolder"
            }
        }
        $Destination = Join-Path $TargetFolder $File.Name
        $Number = 1

        # Name taken? Try file (1).ext, file (2).ext, and so on.
        while (Test-Path -LiteralPath $Destination) {
            $Name = '{0} ({1}){2}' -f $File.BaseName, $Number, $File.Extension
            $Destination = Join-Path $TargetFolder $Name
            $Number++
        }

        if ($Apply) {
            [IO.Directory]::CreateDirectory($TargetFolder) | Out-Null
            [IO.File]::Move($File.FullName, $Destination) # This method never overwrites.
            Write-Host "Moved: $($File.Name) -> $Destination"
        } else {
            Write-Host "Preview: $($File.Name) -> $Destination"
        }
    } catch {
        Write-Warning "$($File.Name): $($_.Exception.Message)"
    }
}
