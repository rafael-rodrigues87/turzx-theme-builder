# Creates one picture with AI through OpenRouter and saves it in -Out, with the extension of the format that came. Every run costs money on the account that owns the key.
# The key comes from the .env file, is sent only to openrouter.ai and is never printed.
# Keep this file ASCII only: PowerShell 5.1 misreads UTF-8 without BOM.
param([Parameter(Mandatory)][string]$Scene, [Parameter(Mandatory)][string]$Out, [string]$Data)
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
if (-not $Data) { $Data = $PSScriptRoot } # not as a default above: with -File, 5.1 leaves $PSScriptRoot empty there
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
# for tests: a fake server on this same PC, so they cost nothing
$url = if ($env:TB_IMAGE_URL -like 'http://127.0.0.1:*') { $env:TB_IMAGE_URL } else { 'https://openrouter.ai/api/v1/images' }

# before spending: a picture that was paid for must have where to go
$target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)
[void](New-Item -ItemType Directory -Force (Split-Path $target))

$settings = @{ IMAGE_MODEL = 'meta/muse-image-2' }
if (Test-Path -LiteralPath "$Data\.env") {
  foreach ($line in Get-Content -Encoding UTF8 -LiteralPath "$Data\.env") { if ($line -match '^\s*(\w+)\s*=\s*["'']?(.+?)["'']?\s*$') { $settings[$Matches[1]] = $Matches[2] } }
}
if (-not $settings.OPENROUTER_API_KEY) { throw 'There is no OpenRouter key in the .env file yet.' }

$prompt = [IO.File]::ReadAllText("$PSScriptRoot\scene-prompt.txt").Trim().Replace('{scene}', $Scene.Trim().TrimEnd('.'))
$body = @{ model = $settings.IMAGE_MODEL; prompt = $prompt; aspect_ratio = '4:1'; resolution = '2K' } | ConvertTo-Json
try {
  $answer = Invoke-RestMethod $url -Method Post -Headers @{ Authorization = "Bearer $($settings.OPENROUTER_API_KEY)" } -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes($body)) -TimeoutSec 240
} catch {
  $problem = $_; $code = [int]$problem.Exception.Response.StatusCode
  # in 5.1 the explanation is only in the body of the answer, not in ErrorDetails
  $reason = try { ((New-Object IO.StreamReader $problem.Exception.Response.GetResponseStream(), ([Text.Encoding]::UTF8)).ReadToEnd() | ConvertFrom-Json).error.message } catch {}
  if (-not $reason) { $reason = $problem.Exception.Message }
  if ($code -eq 401) { throw 'OpenRouter did not accept the key. Check it in the .env file.' }
  if ($code -eq 402) { throw "Your OpenRouter account or key has no credit left for this picture. $reason" }
  throw "The picture was not created. OpenRouter said: $reason"
}
$picture = @($answer.data)[0]
if (-not $picture.b64_json) { throw 'OpenRouter answered without a picture. Try again with another description.' }
$extension = @{ 'image/jpeg' = 'jpg'; 'image/webp' = 'webp' }["$($picture.media_type)"]; if (-not $extension) { $extension = 'png' }
$file = [IO.Path]::ChangeExtension($target, $extension)
[IO.File]::WriteAllBytes($file, [Convert]::FromBase64String($picture.b64_json))
[pscustomobject]@{ file = $file; model = $settings.IMAGE_MODEL; cost = $answer.usage.cost }
