# Local page to build TURZX themes. start.cmd opens it. Runs on powershell.exe 5.1 and uses the ffmpeg.exe that comes with TURZX.
# Listens on 127.0.0.1 only and refuses requests that come from other sites.
# Keep this file ASCII only: PowerShell 5.1 misreads UTF-8 without BOM.
# With -Draft it opens no page: it saves one theme under "Your themes" and ends. That is how an AI assistant uses it, see AGENTS.md.
param([string]$Turzx, [string]$Data = $PSScriptRoot, [int]$Port, [switch]$NoBrowser, [string]$Draft, [string]$Layout, [string]$Picture, [double]$Position = 0.5)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding $false
$UTF8 = New-Object Text.UTF8Encoding $false
$PREFIX = 'tb-' # every file written in the TURZX folder starts with this, so factory themes are never touched
$COVER = 'scale=1920:480:force_original_aspect_ratio=increase:flags=lanczos'
$SECONDS = 30 # shortcut: videos are cut here because the storage limit of the screen is unknown; raise it once someone measures it

# --- where TURZX is
$NEEDED = @('TURZX.exe', 'ffmpeg.exe', 'theme\4801920', 'video\4801920') + @('AMD', 'Dragon Ball', 'Earth Theme' | ForEach-Object { "restore\4801920\$_.turtheme" })
function Get-Missing($dir) { $NEEDED | Where-Object { -not (Test-Path -LiteralPath (Join-Path $dir $_)) } }
function Find-Turzx {
  if (Test-Path -LiteralPath "$Data\settings.json") {
    $saved = (Get-Content -Raw -Encoding UTF8 -LiteralPath "$Data\settings.json" | ConvertFrom-Json).turzx
    if ($saved -and -not (Get-Missing $saved)) { return $saved }
  }
  $dirs = foreach ($d in [IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady }) {
    foreach ($p in '', 'Program Files', 'Program Files (x86)') { Get-ChildItem -Path (Join-Path "$($d.Name)$p" 'TURZX*') -Directory -ErrorAction Ignore }
  }
  $found = $dirs | Sort-Object LastWriteTime -Descending | Where-Object { -not (Get-Missing $_.FullName) } | Select-Object -First 1
  if ($found) { return $found.FullName }
  # "Start with Windows" in the app leaves a scheduled task that knows the folder
  Get-ScheduledTask -TaskName 'TempMonitor*' -ErrorAction Ignore | ForEach-Object { $_.Actions.Execute } |
    Where-Object { $_ -like '*TURZX.exe*' } | ForEach-Object { Split-Path $_.Trim('"') } | Where-Object { -not (Get-Missing $_) } | Select-Object -First 1
}
function Set-Folder([string]$path) {
  $path = $path.Trim().Trim('"').TrimEnd('\')
  if ($path -like '*.exe') { $path = Split-Path $path }
  if (-not $path -or -not (Test-Path -LiteralPath $path -PathType Container)) { throw 'That folder does not exist. Paste the full path, for example C:\TURZX-V3.1.0-ENG' }
  $missing = @(Get-Missing $path)
  if ($missing) { throw "That does not look like the TURZX folder. Missing: $($missing -join ', ')" }
  [IO.File]::WriteAllText("$Data\settings.json", (@{ turzx = $path } | ConvertTo-Json), $UTF8)
  $script:Turzx = $path
}

# --- pictures and videos
function Invoke-Program($exe, $arguments) {
  $ErrorActionPreference = 'Continue' # in 5.1, anything a program writes to stderr would stop the script
  $output = @(& $exe @arguments 2>&1 | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
  if ($LASTEXITCODE) { throw ($output -join ' ') }
  $output
}
# options such as -c:v must be quoted: PowerShell would split them at the colon
# Only formats that keep everything in one file. A playlist with the name of a video would make ffmpeg open other files of this PC, or a folder on a server.
$FORMATS = 'mov,matroska,webm,avi,mpegts,mpeg,asf,flv,ogg,gif,apng,image2,jpeg_pipe,png_pipe,webp_pipe,bmp_pipe,tiff_pipe'
function Invoke-Ffmpeg { Invoke-Program "$Turzx\ffmpeg.exe" (@('-nostdin', '-v', 'error', '-y', '-format_whitelist', $FORMATS) + $args) }

function Save-Upload($stream) {
  if (-not $Turzx) { throw 'Tell me where TURZX is installed first.' }
  $id = [guid]::NewGuid().ToString('N'); $dir = "$Data\uploads\$id"
  [void](New-Item -ItemType Directory -Force $dir)
  $file = [IO.File]::Create("$dir\source"); try { $stream.CopyTo($file) } finally { $file.Close() }
  try {
    $frames = @(Invoke-Ffmpeg -i "$dir\source" -map 0:v:0 '-frames:v' 2 -f framemd5 - | Where-Object { $_ -match '^0,' }).Count
    if (-not $frames) { throw 'no frames' }
    # a video often starts on a black frame: "thumbnail" picks a typical one out of the first two seconds
    Invoke-Ffmpeg -i "$dir\source" -map 0:v:0 -vf "$COVER,thumbnail=48" '-frames:v' 1 -map_metadata -1 "$dir\frame.png"
  } catch { Write-Host "  $($_.Exception.Message)"; Remove-Item -Recurse -Force -LiteralPath $dir; throw 'This file could not be read as a picture or a video. Try a JPG, PNG or MP4.' }
  if ($frames -gt 1) { [IO.File]::WriteAllText("$dir\video", '') }
  @{ id = "uploads/$id"; video = $frames -gt 1 }
}

function New-Picture($request) {
  if (-not $Turzx) { throw 'Tell me where TURZX is installed first.' } # checked before spending the person's money
  if (-not ([string]$request.scene).Trim()) { throw 'Describe the picture first.' }
  # kept outside uploads, where old files are deleted: the person paid for this picture
  $made = & "$PSScriptRoot\image.ps1" -Scene $request.scene -Out "$Data\pictures\$(Get-Date -Format yyyyMMdd-HHmmss)" -Data $Data
  $stream = [IO.File]::OpenRead($made.file); try { $upload = Save-Upload $stream } finally { $stream.Close() }
  $upload.cost = $made.cost; $upload.file = Split-Path $made.file -Leaf; $upload
}
# the key never goes through the page: the person types it in Notepad
function Open-KeyFile {
  if (-not (Test-Path -LiteralPath "$Data\.env")) { Copy-Item -LiteralPath "$PSScriptRoot\.env.example" "$Data\.env" }
  Start-Process notepad.exe "`"$Data\.env`""
}

# --- creating a theme
function Get-Slug([string]$name) {
  $plain = $name.Normalize('FormD') -replace '\p{Mn}', ''
  $slug = ($plain.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
  if (-not $slug) { throw 'Give your theme a name with letters or numbers.' }
  $slug.Substring(0, [math]::Min(40, $slug.Length)).Trim('-')
}
function Get-Hash($file) { $s = [IO.File]::OpenRead($file); try { [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($s)) } finally { $s.Close() } }
function Install-Theme($work, $file) {
  $backup = "$Data\backup\$(Get-Date -Format yyyyMMdd-HHmmss)"
  $copies = [ordered]@{ 'background.mp4.h264' = "video\4801920\$file.mp4.h264"; 'background.mp4' = "video\4801920\$file.mp4"; 'theme.turtheme' = "theme\4801920\$file.turtheme" }
  foreach ($name in $copies.Keys) {
    $from = "$work\$name"; $to = "$Turzx\$($copies[$name])"
    if (-not (Test-Path -LiteralPath $from)) { continue }
    try {
      if (Test-Path -LiteralPath $to) {
        # the app locks the video it is playing, so an identical file is left alone
        if ((Get-Hash $from) -eq (Get-Hash $to)) { continue }
        [void](New-Item -ItemType Directory -Force $backup)
        [IO.File]::Copy($to, "$backup\$(Split-Path $to -Leaf)")
      }
      [IO.File]::Copy($from, $to, $true)
    } catch {
      $e = $_.Exception.GetBaseException()
      if ($e -is [UnauthorizedAccessException]) { throw (Get-DeniedText) }
      if ($e -is [IO.IOException] -and ($e.HResult -band 0xFFFF) -in 32, 33) { throw "TURZX is using $(Split-Path $to -Leaf) right now. Pick another theme in TURZX, press Run, and create this one again." }
      throw
    }
  }
}
function Get-DeniedText { "Windows did not allow writing in $Turzx. Close the black window of the builder, right-click start.cmd, choose 'Run as administrator' and create the theme again. Your work is not lost: it will be waiting under 'Your themes'." }

function New-Theme($request) {
  if (-not $Turzx) { throw 'Tell me where TURZX is installed first.' }
  if ($request.media -notmatch '^(uploads/[0-9a-f]{32}|(examples|themes)/[a-z0-9-]+)$') { throw 'Unknown picture or video.' }
  $slug = Get-Slug $request.name; $file = "$PREFIX$slug"
  $root = if ($request.media -like 'examples/*') { $PSScriptRoot } else { $Data }
  $media = Join-Path $root $request.media
  $work = "$Data\build\$file"; $mine = "$Data\themes\$slug"
  if (Test-Path -LiteralPath $work) { Remove-Item -Recurse -Force -LiteralPath $work }
  [void](New-Item -ItemType Directory -Force $work, $mine)
  try {
    [IO.File]::WriteAllText("$work\theme.json", [string]$request.theme, $UTF8)
    if ($request.media -like 'uploads/*') {
      $f = [math]::Min(1.0, [math]::Max(0.0, [double]$request.position)) # 1.0 and 0.0: with 1 and 0, PowerShell rounds
      $crop = "crop=1920:480:(iw-ow)*${f}:(ih-oh)*$f,setsar=1"
      Invoke-Ffmpeg -i "$media\frame.png" -vf $crop '-frames:v' 1 "$work\background.png"
      if (Test-Path -LiteralPath "$media\video") {
        # The screen wants the video upright, turned 90 degrees clockwise: 480x1920, 24 fps, H.264 Baseline, no B-frames.
        # -map_metadata -1 drops what phones store in the file, such as the place where it was filmed.
        Invoke-Ffmpeg -i "$media\source" -t $SECONDS -map 0:v:0 -vf "fps=24,$COVER,$crop,transpose=clock,format=yuv420p" -map_metadata -1 `
          '-c:v' libx264 '-profile:v' baseline -level 3.1 -preset slow -crf 18 -maxrate 8M -bufsize 8M -movflags +faststart "$work\background.mp4"
      }
    } else { Get-ChildItem -LiteralPath $media | Where-Object Name -in 'background.png', 'background.mp4' | Copy-Item -Destination $work }
    if (Test-Path -LiteralPath "$work\background.mp4") {
      # a theme received from someone else brings its own video
      $fits = try { Invoke-Ffmpeg -i "$work\background.mp4" '-frames:v' 1 -f framemd5 - | Where-Object { $_ -match '^#dimensions 0: 480x1920$' } } catch { Write-Host "  $($_.Exception.Message)" }
      if (-not $fits) { throw 'The video of this theme is not in the format of the screen. Drop the original video on the page and create it again.' }
      Invoke-Ffmpeg -i "$work\background.mp4" -c copy '-bsf:v' h264_mp4toannexb -f h264 "$work\background.mp4.h264"
    }
    $result = @(Invoke-Program powershell.exe @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$PSScriptRoot\theme.ps1", '-Folder', $work, '-Turzx', $Turzx, '-Name', $file))
    # what stays in themes\ is what can be shared: never the .turtheme
    Remove-Item -LiteralPath "$mine\background.mp4" -ErrorAction Ignore
    Get-ChildItem -LiteralPath $work | Where-Object Name -in 'theme.json', 'background.png', 'background.mp4', 'preview.png' | Copy-Item -Destination $mine
    if (-not $Draft) { Install-Theme $work $file }
    @{ theme = $file; id = "themes/$slug"; pieces = [int]($result[-1] -replace '\D') }
  } finally {
    Remove-Item -Recurse -Force -LiteralPath $work
    if (-not (Get-ChildItem -LiteralPath $mine)) { Remove-Item -LiteralPath $mine }
  }
}

# Takes a theme out of the page and out of TURZX. Everything goes to the Recycle Bin.
function Remove-Theme([string]$id) {
  if ($id -notmatch '^themes/([a-z0-9-]+)$') { throw 'Unknown theme.' }
  if (-not $Turzx) { throw 'Tell me where TURZX is installed first.' }
  $mine = "$Data\themes\$($Matches[1])"; $file = "$PREFIX$($Matches[1])"
  $files = @("theme\4801920\$file.turtheme", "video\4801920\$file.mp4", "video\4801920\$file.mp4.h264" | ForEach-Object { "$Turzx\$_" } | Where-Object { Test-Path -LiteralPath $_ })
  foreach ($f in $files) { # all of them are checked before the first one goes, so a theme is never left in half
    try { [IO.File]::Open($f, 'Open', 'ReadWrite', 'None').Close() } catch {
      if ($_.Exception.GetBaseException() -is [UnauthorizedAccessException]) { throw "Windows did not allow deleting in $Turzx. Close the black window of the builder, right-click start.cmd, choose 'Run as administrator' and delete the theme again." }
      throw "TURZX is using $(Split-Path $f -Leaf) right now. Pick another theme in TURZX, press Run, and delete this one again."
    }
  }
  Add-Type -AssemblyName Microsoft.VisualBasic
  foreach ($f in $files) { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($f, 'OnlyErrorDialogs', 'SendToRecycleBin') }
  if (Test-Path -LiteralPath $mine) { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($mine, 'OnlyErrorDialogs', 'SendToRecycleBin') }
}

# --- the page
function Get-Designs($root, $kind) {
  Get-ChildItem -LiteralPath "$root\$kind" -Directory -ErrorAction Ignore | Where-Object { $_.Name -match '^[a-z0-9-]+$' -and (Test-Path -LiteralPath "$($_.FullName)\theme.json") -and (Test-Path -LiteralPath "$($_.FullName)\background.png") } |
    ForEach-Object { @{ id = "$kind/$($_.Name)"; video = Test-Path -LiteralPath "$($_.FullName)\background.mp4" } }
}
function Send($response, $code, $type, [byte[]]$bytes) {
  $response.StatusCode = $code; $response.ContentType = $type
  $response.Headers['Cache-Control'] = 'no-store'
  $response.Headers['X-Content-Type-Options'] = 'nosniff'
  $response.Headers['Content-Security-Policy'] = "default-src 'self' 'unsafe-inline'; img-src 'self' data:; frame-ancestors 'none'"
  $response.ContentLength64 = $bytes.Length
  $response.OutputStream.Write($bytes, 0, $bytes.Length)
}
function Send-Json($response, $code, $data) { Send $response $code 'application/json; charset=utf-8' $UTF8.GetBytes((ConvertTo-Json $data -Depth 5 -Compress)) }
function Test-Foreign($request) {
  $origin = $request.Headers['Origin']; $site = $request.Headers['Sec-Fetch-Site']
  # the Host check stops a site whose name was pointed at 127.0.0.1; browsers always send Origin on POST
  $request.UserHostName -ne "127.0.0.1:$Port" -or ($origin -and $origin -ne $address) -or
    ($request.HttpMethod -ne 'GET' -and $origin -ne $address) -or ($site -and $site -notin 'same-origin', 'none')
}
function Invoke-Route($request, $response) {
  $path = $request.Url.AbsolutePath
  if ($request.HttpMethod -eq 'POST') {
    if ($path -eq '/api/upload') { return Send-Json $response 200 (Save-Upload $request.InputStream) }
    $body = (New-Object IO.StreamReader $request.InputStream, $UTF8).ReadToEnd() | ConvertFrom-Json
    if ($path -eq '/api/folder') { Set-Folder $body.path; return Send-Json $response 200 @{ turzx = $Turzx } }
    if ($path -eq '/api/image') { return Send-Json $response 200 (New-Picture $body) }
    if ($path -eq '/api/key') { Open-KeyFile; return Send-Json $response 200 @{} }
    if ($path -eq '/api/delete') { Remove-Theme $body.id; return Send-Json $response 200 @{} }
    if ($path -eq '/api/theme') { return Send-Json $response 200 (New-Theme $body) }
  } elseif ($path -eq '/api/state') {
    return Send-Json $response 200 @{ turzx = $Turzx; examples = @(Get-Designs $PSScriptRoot 'examples'); themes = @(Get-Designs $Data 'themes')
      key = (Test-Path -LiteralPath "$Data\.env") -and [bool](Select-String -LiteralPath "$Data\.env" -Pattern '^\s*OPENROUTER_API_KEY\s*=\s*\S' -Quiet) }
  } else {
    $file = if ($path -eq '/') { "$PSScriptRoot\web\index.html" } elseif ($path -in '/sensors.json', '/scene-prompt.txt') { "$PSScriptRoot$path" }
    elseif ($path -match '^/examples/[a-z0-9-]+/(theme\.json|background\.png)$') { "$PSScriptRoot$path" }
    elseif ($path -match '^/(themes/[a-z0-9-]+/(theme\.json|background\.png)|uploads/[0-9a-f]{32}/frame\.png)$') { "$Data$path" }
    if ($file -and (Test-Path -LiteralPath $file)) {
      $type = @{ '.html' = 'text/html; charset=utf-8'; '.json' = 'application/json; charset=utf-8'; '.png' = 'image/png'; '.txt' = 'text/plain; charset=utf-8' }[[IO.Path]::GetExtension($file)]
      return Send $response 200 $type ([IO.File]::ReadAllBytes($file))
    }
  }
  Send-Json $response 404 @{ error = 'Not found.' }
}

if ($Turzx) { $Turzx = $Turzx.TrimEnd('\'); $missing = @(Get-Missing $Turzx); if ($missing) { throw "Missing in ${Turzx}: $($missing -join ', ')" } } else { $Turzx = Find-Turzx }

if ($Draft) {
  $media = "themes/$(Get-Slug $Draft)"
  if ($Picture) { $stream = [IO.File]::OpenRead((Resolve-Path -LiteralPath $Picture).ProviderPath); try { $media = (Save-Upload $stream).id } finally { $stream.Close() } }
  elseif (-not (Test-Path -LiteralPath "$Data\$media\background.png")) { throw 'A new theme needs a picture or video: use -Picture.' }
  try { $made = New-Theme ([pscustomobject]@{ name = $Draft; media = $media; position = $Position; theme = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $Layout).ProviderPath) }) }
  finally { if ($Picture) { Remove-Item -Recurse -Force -LiteralPath "$Data\$media" } }
  Write-Host "Saved in $($made.id) with $($made.pieces) pieces. Look at $($made.id)/preview.png. Nothing was written in TURZX: the person opens start.cmd, picks it under 'Your themes' and presses Create theme."
  exit
}

# not all of them: the page may still be open from before, or another window of the builder may be using one
Get-ChildItem -LiteralPath "$Data\uploads" -Directory -ErrorAction Ignore | Where-Object LastWriteTime -lt (Get-Date).AddDays(-1) | Remove-Item -Recurse -Force

$listener = $null
foreach ($Port in $(if ($Port) { $Port } else { 47920..47929 })) {
  $address = "http://127.0.0.1:$Port"
  $listener = New-Object Net.HttpListener
  $listener.Prefixes.Add("$address/")
  try { $listener.Start(); break } catch { $listener = $null }
}
if (-not $listener) { throw 'No free port from 47920 to 47929. Close other copies of the builder and try again.' }
Write-Host "`n  TURZX theme builder is running at $address`n  Keep this window open while you use it. Close it when you are done.`n"
if (-not $NoBrowser) { Start-Process "$address/" }

while ($true) {
  $context = $listener.GetContext()
  try {
    if (Test-Foreign $context.Request) { Send-Json $context.Response 403 @{ error = 'Requests from other sites are refused.' } }
    else { Invoke-Route $context.Request $context.Response }
  } catch {
    Write-Host "  $($_.Exception.Message)"
    try { Send-Json $context.Response 400 @{ error = $_.Exception.Message } } catch {} # the page was closed before the answer
  } finally { try { $context.Response.Close() } catch {} }
}
