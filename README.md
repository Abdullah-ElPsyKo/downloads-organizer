# Downloads Organizer

Simple PowerShell script to sort downloads by file type, including ISOs and torrents.

```powershell
.\Organize-Downloads.ps1         # preview
.\Organize-Downloads.ps1 -Apply  # move files
```

Options: `-DownloadsPath 'D:\Downloads'`, `-MinimumAgeMinutes 30`.
Edit categories in `$Categories`.

Defaults: wait 10 minutes, leave subfolders alone, never overwrite.

Task Scheduler: hourly, do not start a new instance if already running.
- Program: `powershell.exe`
- Arguments: `-NoProfile -ExecutionPolicy Bypass -File "D:\sys_prog\downloads-organizer\Organize-Downloads.ps1" -Apply`
