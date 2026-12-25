# Writes the .turtheme file of one theme: background, frames, lines and sensors in place.
# A .turtheme is a .NET object saved with BinaryFormatter, so this needs powershell.exe 5.1 and the TURZX.exe installed on this PC.
# Pieces are cloned from three factory themes in the app's restore folder and only their fields change. No other .turtheme is ever read.
# Reads theme.json, background.png and, for a video, background.mp4 from -Folder. Writes theme.turtheme and preview.png there.
# Keep this file ASCII only: PowerShell 5.1 misreads UTF-8 without BOM.
param([Parameter(Mandatory)][string]$Folder, [Parameter(Mandatory)][string]$Turzx, [Parameter(Mandatory)][string]$Name)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding $false
trap { [Console]::Error.WriteLine($_.Exception.Message); exit 1 }
Add-Type -AssemblyName System.Drawing, PresentationCore, WindowsBase
$W = 1920; $H = 480
$app = [Reflection.Assembly]::LoadFrom("$Turzx\TURZX.exe")
[AppDomain]::CurrentDomain.add_AssemblyResolve({ param($s, $e) if ($e.Name -like 'UsbMonitorL*') { return $app } })
$bf = New-Object Runtime.Serialization.Formatters.Binary.BinaryFormatter
$inv = [Globalization.CultureInfo]::InvariantCulture

$SENSORS = New-Object Collections.Hashtable
foreach ($s in (Get-Content -Raw -Encoding UTF8 -LiteralPath "$PSScriptRoot\sensors.json" | ConvertFrom-Json)) { $SENSORS[$s.id] = $s }

function Get-Field($o, $field) {
  for ($t = $o.GetType(); $t; $t = $t.BaseType) {
    foreach ($n in "<$field>k__BackingField", $field) { $f = $t.GetField($n, 'Instance,Public,NonPublic,DeclaredOnly'); if ($f) { return $f } }
  }
  throw "TURZX has no field called $field in $($o.GetType().Name). This version of the app may not be supported."
}
function Get-Value($o, $field) { , (Get-Field $o $field).GetValue($o) }
function Set-Value($o, $fields) {
  foreach ($k in $fields.Keys) {
    $f = Get-Field $o $k; $v = $fields[$k]
    if ($v -is [psobject]) { $v = $v.psobject.BaseObject }
    if ($null -ne $v -and $f.FieldType.IsPrimitive) { $v = [Convert]::ChangeType($v, $f.FieldType, $inv) }
    $f.SetValue($o, $v)
  }
}
function Read-Theme($file) { $s = [IO.File]::OpenRead($file); try { $bf.Deserialize($s) } finally { $s.Close() } }
function Copy-Object($o) { $m = New-Object IO.MemoryStream; $bf.Serialize($m, $o); $m.Position = 0; $bf.Deserialize($m) }
function Get-Or($v, $default) { if ($null -eq $v) { $default } else { $v } }
# theme.json may come from another person: every number is checked here before it reaches the app.
function Get-Number($p, $field, $min, $max, $default) {
  $v = Get-Or $p.$field $default; $n = 0.0
  if (-not [double]::TryParse([string]$v, 'Float', $inv, [ref]$n) -or -not ($n -ge $min -and $n -le $max)) {
    throw "'$field' in a piece of type '$($p.type)' must be a number from $min to $max, and it is '$v'."
  }
  $n
}
function Get-Color($color, $default) {
  $c = [string](Get-Or $color $default); if ($COLORS[$c]) { $c = $COLORS[$c] }
  if ($c -notmatch '^#[0-9a-fA-F]{6}$') { throw "'$c' is not a color. Use #RRGGBB or one of: $($COLORS.Keys -join ', ')." }
  [Drawing.ColorTranslator]::FromHtml($c)
}

$theme = Get-Content -Raw -Encoding UTF8 -LiteralPath "$Folder\theme.json" | ConvertFrom-Json
# color names the pieces use; theme.json changes them in "colors"
$COLORS = @{ accent = '#E01224'; label = '#FF2A3A'; track = '#3A1518'; value = '#FFFFFF' }
if ($theme.colors) { foreach ($c in $theme.colors.psobject.Properties) { $COLORS[$c.Name] = [string]$c.Value } }

$out = Read-Theme "$Turzx\restore\4801920\AMD.turtheme"
$model = @{}
foreach ($factory in $out, (Read-Theme "$Turzx\restore\4801920\Dragon Ball.turtheme"), (Read-Theme "$Turzx\restore\4801920\Earth Theme.turtheme")) {
  foreach ($g in (Get-Value $factory GraphList)) {
    $t = Get-Value $g TypeName
    if (-not $model[$t]) { $model[$t] = $g }
  }
}
$list = Get-Value $out GraphList
$list.Clear()

$preview = New-Object Drawing.Bitmap $W, $H
$canvas = [Drawing.Graphics]::FromImage($preview)
$canvas.SmoothingMode = 'AntiAlias'; $canvas.TextRenderingHint = 'AntiAlias'
$FONT = 'Bahnschrift SemiBold' # ships with Windows 10 and 11
if ($FONT -notin [Drawing.FontFamily]::Families.Name) { throw "The Windows font '$FONT' was not found on this PC." }

function Add-Layer($bitmap, $label) {
  $p = Copy-Object $model.Image
  Set-Value $p @{ bitmap = $bitmap; O_bitmap = $bitmap; ImgName = "$label.png"; _DisplayName = $label; posX = 0; posY = 0; zoom_rate = 1 }
  $list.Add($p); $canvas.DrawImage($bitmap, 0, 0, $W, $H)
}

# --- background
$source = [Drawing.Image]::FromFile("$Folder\background.png")
$background = New-Object Drawing.Bitmap $W, $H
$g = [Drawing.Graphics]::FromImage($background); $g.Clear([Drawing.Color]::Black); $g.DrawImage($source, 0, 0, $W, $H); $g.Dispose(); $source.Dispose()
if (Test-Path -LiteralPath "$Folder\background.mp4") {
  $video = "$Turzx\video\4801920\$Name.mp4" # the app keeps the full path, so the theme has to be written on the PC that uses it
  $p = Copy-Object $model.Animation
  Set-Value $p @{ bitmap = $background; O_bitmap = $background; S_bitmap = $background; FilePath = $video; _DisplayName = 'background' }
  $list.Add($p); $canvas.DrawImage($background, 0, 0, $W, $H)
  Set-Value $out @{ videoPath = $video; o_videoPath = $video; videoTargetPath = "/mnt/UDISK/video/$Name.mp4"; videoName = "$Name.mp4"; FrameRate = 25 }
} else {
  Add-Layer $background 'background'
  Set-Value $out @{ videoPath = ''; o_videoPath = ''; videoTargetPath = ''; videoName = ''; FrameRate = 0 }
}

# --- frames and lines: a single drawing under the numbers, with the lines over the frames
$STYLES = @{ box = 'cut', 'round', 'circle', 'thin', 'corners', 'title', 'side', 'none'; line = 'plain', 'glow', 'fade', 'dashes', 'start', 'pointer' }
$shapes = @($theme.pieces | Where-Object type -eq 'box') + @($theme.pieces | Where-Object type -eq 'line')
if ($shapes) {
  $b = New-Object Drawing.Bitmap $W, $H
  $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'
  function New-Points { [Drawing.PointF[]]@(for ($i = 0; $i -lt $args.Count; $i += 2) { New-Object Drawing.PointF $args[$i], $args[$i + 1] }) }
  function New-Pen($width, $alpha = 255) { New-Object Drawing.Pen ([Drawing.Color]::FromArgb($alpha, $color)), $width }
  $GLOW = @(4.5, 40), @(2.5, 80), @(1, 255) # times the width of the line, opacity
  foreach ($c in $shapes) {
    $color = Get-Color $c.color 'accent'; $solid = New-Object Drawing.SolidBrush $color
    $x = Get-Number $c x 0 $W; $y = Get-Number $c y 0 $H
    $style = [string](Get-Or $c.style $STYLES[$c.type][0])
    if ($style -notin $STYLES[$c.type]) { throw "Unknown style '$style' in a piece of type '$($c.type)'. Use one of: $($STYLES[$c.type] -join ', ')." }
    if ($c.type -eq 'line') {
      $len = Get-Number $c w 20 $W; $thick = Get-Number $c thickness 1 20 3; $k = [math]::Min(60, $len / 3)
      $kept = $g.Save(); $g.TranslateTransform($x, $y); $g.RotateTransform((Get-Number $c angle 0 360 0))
      if ($style -eq 'fade') {
        $r = New-Object Drawing.RectangleF 0, (-$thick / 2), $len, $thick
        $fade = New-Object Drawing.Drawing2D.LinearGradientBrush $r, $color, ([Drawing.Color]::FromArgb(0, $color)), ([Drawing.Drawing2D.LinearGradientMode]::Horizontal)
        $fade.WrapMode = 'TileFlipX' # without it the far end gets a dot in the full color
        $g.FillRectangle($fade, $r)
      } elseif ($style -eq 'glow') { foreach ($e in $GLOW) { $g.DrawLine((New-Pen ($thick * $e[0]) $e[1]), 0, 0, $len, 0) } }
      elseif ($style -eq 'pointer') {
        $drop = if ($c.flip) { -$k } else { $k }; $dot = 2 * $thick + 2
        $g.DrawLines((New-Pen $thick), (New-Points 0 0 ($len - $k) 0 $len $drop)); $g.FillEllipse($solid, $len - $dot, $drop - $dot, 2 * $dot, 2 * $dot)
      } else {
        $pen = New-Pen $thick; if ($style -eq 'dashes') { $pen.DashPattern = [single[]](4, 3) }
        $g.DrawLine($pen, 0, 0, $len, 0); if ($style -eq 'start') { $g.DrawLine((New-Pen ($thick * 3)), 0, 0, $k, 0) }
      }
      $g.Restore($kept); continue
    }
    $bw = Get-Number $c w 30 $W; $bh = Get-Number $c h 30 $H; $x2 = $x + $bw; $y2 = $y + $bh
    $k = [math]::Min(22, [math]::Min($bw, $bh) / 3); $path = New-Object Drawing.Drawing2D.GraphicsPath
    if ($style -eq 'cut') { $path.AddPolygon((New-Points ($x + $k) $y $x2 $y $x2 ($y2 - $k) ($x2 - $k) $y2 $x $y2 $x ($y + $k))) }
    elseif ($style -eq 'circle') { $path.AddEllipse([single]$x, [single]$y, [single]$bw, [single]$bh) }
    elseif ($style -in 'round', 'none') {
      foreach ($e in @($x, $y, 180), @(($x2 - 2 * $k), $y, 270), @(($x2 - 2 * $k), ($y2 - 2 * $k), 0), @($x, ($y2 - 2 * $k), 90)) { $path.AddArc([single]$e[0], [single]$e[1], [single](2 * $k), [single](2 * $k), $e[2], 90) }
      $path.CloseFigure()
    } else { $path.AddRectangle((New-Object Drawing.RectangleF $x, $y, $bw, $bh)) }
    $g.FillPath((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb([int](255 * (Get-Number $c opacity 0 1 0.5)), 0, 0, 0))), $path)
    if ($style -in 'cut', 'round', 'circle') { foreach ($e in $GLOW) { $g.DrawPath((New-Pen (2 * $e[0]) $e[1]), $path) } }
    elseif ($style -in 'thin', 'title') { $g.DrawPath((New-Pen 2), $path) }
    if ($style -eq 'cut') {
      $corner = New-Object Drawing.Pen ([Drawing.Color]::White), 4; $ax = [math]::Min(100, $bw - $k); $ay = [math]::Min(60, $bh - $k)
      $g.DrawLines($corner, (New-Points $x ($y + $ay) $x ($y + $k) ($x + $k) $y ($x + $ax) $y))
      $g.DrawLines($corner, (New-Points $x2 ($y2 - $ay) $x2 ($y2 - $k) ($x2 - $k) $y2 ($x2 - $ax) $y2))
    } elseif ($style -eq 'corners') {
      $a = [math]::Min(40, [math]::Min($bw, $bh) / 3)
      foreach ($e in @($x, $y, $a, $a), @($x2, $y, (-$a), $a), @($x2, $y2, (-$a), (-$a)), @($x, $y2, $a, (-$a))) { $g.DrawLines((New-Pen 4), (New-Points $e[0] ($e[1] + $e[3]) $e[0] $e[1] ($e[0] + $e[2]) $e[1])) }
    } elseif ($style -eq 'title') { $g.FillRectangle($solid, [single]$x, [single]$y, [single]$bw, [single][math]::Min(44, $bh / 3)) }
    elseif ($style -eq 'side') { $g.FillRectangle($solid, [single]$x, [single]$y, 8, [single]$bh) }
  }
  $g.Dispose(); Add-Layer $b 'frames'
}

# --- sensors and texts
$ALIGN = @{ left = 0; center = 1; right = 2 }
$TYPES = @{ data = 'Data'; text = 'Text'; bar = 'StatuBar'; ring = 'ArchBar'; chart = 'Chart' }
foreach ($c in $theme.pieces | Where-Object type -notin 'box', 'line') {
  $t = $TYPES[[string]$c.type]
  if (-not $t) { throw "Unknown piece type '$($c.type)'. Use one of: box, line, $($TYPES.Keys -join ', ')." }
  $p = Copy-Object $model[$t]
  $m = Get-Value $p m_data
  $x = Get-Number $c x 0 $W; $y = Get-Number $c y 0 $H
  $color = Get-Color $c.color $(if ($t -eq 'Data') { 'value' } elseif ($t -eq 'Text') { 'label' } else { 'accent' })
  if ($t -eq 'Text') {
    $value = [string]$c.text; $label = "Text--$value"
    Set-Value $m @{ ValueWithUnit = $value; _Value = $value }
  } else {
    $s = $SENSORS[[string]$c.sensor]
    if (-not $s -or -not (Get-Value $p AcceptDataList).Contains($s.id)) { throw "A piece of type '$($c.type)' cannot show the sensor '$($c.sensor)'. It accepts: $((Get-Value $p AcceptDataList) -join ', ')." }
    $unit = Get-Or $c.unit $true; $sample = [string]$s.value
    if ($c.sub -and $s.subs) { $sample = $s.subs.($c.sub); if (-not $sample) { throw "The sensor $($s.id) has no format '$($c.sub)'. Use one of: $($s.subs.psobject.Properties.Name -join ', ')." } }
    elseif ($c.sub -and [string]$c.sub -ne $s.sub -and [string]$c.sub -notmatch '^[A-Za-z0-9]{1,2}\z') { throw "'sub' of $($s.id) must be one or two letters or numbers, and it is '$($c.sub)'." }
    $value = if ($unit) { "$sample$($s.unit)" } else { $sample }
    $label = "Data--$($s.name)"
    Set-Value $m @{ DataName = $s.id; Sanma_Eng_Name = $s.app; DisplayName = $s.name; SubName = (Get-Or $c.sub $s.sub); ValueWithUnit = $value; _Value = $sample; ShowUnit = $unit; Rate = $s.part }
  }
  Set-Value $p @{ posX = $x; posY = $y; _DisplayName = $label }
  $brush = New-Object Drawing.SolidBrush $color
  if ($t -in 'Data', 'Text') {
    $size = Get-Number $c size 6 300
    $fc = Get-Value $p fontConfig; $side = [string](Get-Or $c.align 'left')
    if (-not $ALIGN.ContainsKey($side)) { throw "'align' must be left, center or right, and it is '$side'." }
    Set-Value $fc @{ name = $FONT; size = $size; color = $color; isBold = $false }
    Set-Value (Get-Value $fc alignment) @{ index = $ALIGN[$side]; displayName = $side }
    $sf = New-Object Drawing.StringFormat; $sf.Alignment = [Drawing.StringAlignment]$ALIGN[$side]
    $canvas.DrawString($value, (New-Object Drawing.Font $FONT, $size, ([Drawing.FontStyle]::Regular), ([Drawing.GraphicsUnit]::Point)), $brush, [single]$x, [single]$y, $sf)
  } else {
    $back = Get-Color $c.back 'track'
    if ($t -eq 'ArchBar') {
      $d = Get-Number $c d 20 $H; $thick = Get-Number $c thickness 1 ($d / 2) ([math]::Min(14.0, $d / 2))
      Set-Value $p @{ diameter = $d; archWidth = $thick; startPer = 0; totalAngel = 360; FrontColor = $color; BackColor = $back }
      $r = New-Object Drawing.RectangleF ($x + $thick / 2), ($y + $thick / 2), ($d - $thick), ($d - $thick)
      $canvas.DrawArc((New-Object Drawing.Pen $back, $thick), $r, -90, 360)
      $canvas.DrawArc((New-Object Drawing.Pen $color, $thick), $r, -90, [single](360 * $s.part))
    } else {
      $pw = Get-Number $c w 1 $W; $ph = Get-Number $c h 1 $H
      if ($t -eq 'StatuBar') {
        Set-Value $p @{ width = $pw; height = $ph; FrontColor = $color; BackColor = $back; radius = 0; fillBack = $true; trBack = $false; useSubsection = $false }
        $canvas.FillRectangle((New-Object Drawing.SolidBrush $back), [single]$x, [single]$y, [single]$pw, [single]$ph)
        $canvas.FillRectangle($brush, [single]$x, [single]$y, [single]($pw * $s.part), [single]$ph)
      } else {
        $col = 5; $max = Get-Number $c max 1 1000000 100
        Set-Value $p @{ _width = $pw; _height = $ph; maxValue = $max; coefficient = $ph / $max; columnWidth = $col; LineColor = $color; FillColor = [Drawing.Color]::FromArgb(60, $color); BorderColor = $back }
        Set-Value $m @{ queueLen = [int]($pw / $col) }
        (Get-Value $m DataQueue).Clear()
        $pts = [Drawing.PointF[]]@(0..[math]::Max(1, [int]($pw / 10)) | ForEach-Object { New-Object Drawing.PointF ($x + $_ * 10), ($y + $ph * (0.55 - 0.3 * [math]::Sin($_ / 2.5))) })
        $canvas.DrawRectangle((New-Object Drawing.Pen $back, 1), [single]$x, [single]$y, [single]$pw, [single]$ph); $canvas.DrawLines((New-Object Drawing.Pen $color, 2), $pts)
      }
    }
  }
  $list.Add($p)
}
$canvas.Dispose()

$file = "$Folder\theme.turtheme"
Set-Value $out @{ name = $Name; width = $W; height = $H; themePic = $preview; themePath = "$Turzx\theme\4801920\$Name.turtheme" }
$s = [IO.File]::Create($file); try { $bf.Serialize($s, $out) } finally { $s.Close() }
$preview.Save("$Folder\preview.png")
# Open the file again before anyone uses it: a broken theme would hang the app when it starts.
$n = (Get-Value (Read-Theme $file) GraphList).Count
if ($n -ne $list.Count) { Remove-Item -LiteralPath $file; throw "The saved theme did not open in full ($n of $($list.Count) pieces)." }
Write-Output "OK $n"
