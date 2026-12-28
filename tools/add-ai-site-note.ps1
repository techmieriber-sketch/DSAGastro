$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding $false

$style = @'
    <style id="ai-site-note">
      body {
        display: flex;
        flex-direction: column;
      }
      .page-shell {
        flex: 1 0 auto;
        min-height: 0;
      }
      .page-shell:has(> .overlay) {
        display: flex;
        flex-direction: column;
      }
      .overlay {
        flex: 1 0 auto;
        min-height: 0;
      }
      .ai-site-note {
        position: relative;
        z-index: 2;
        margin: 0;
        padding: 0.55rem 1.25rem 0.85rem;
        text-align: center;
        color: rgba(255, 255, 255, 0.58);
        font-size: 0.75rem;
        font-weight: 400;
        line-height: 1.45;
        letter-spacing: 0.01em;
        text-shadow: 0 1px 2px rgba(0, 0, 0, 0.55);
      }
      .ai-site-note p {
        margin: 0 auto;
        max-width: 48rem;
        color: inherit;
        font-size: inherit;
        font-weight: inherit;
        line-height: inherit;
        text-shadow: inherit;
      }
    </style>
'@

$footer = @'
    <footer class="ai-site-note">
      <p>Hjemmesidens tekster er genereret ved hjælp af kunstig intelligens. Hjemmesiden er programmeret med assistance fra AI-værktøjet Cursor.</p>
    </footer>
'@

$changed = 0
$skipped = 0
Get-ChildItem -Path $root -Recurse -Filter *.html | ForEach-Object {
  if ($_.FullName -match '\\tools\\') { return }
  $path = $_.FullName
  $text = [IO.File]::ReadAllText($path, $utf8)

  if ($text -match 'class="ai-site-note"') {
    $script:skipped++
    return
  }

  if ($text -notmatch '</head>') {
    throw "Missing </head> in $path"
  }
  if ($text -notmatch '</body>') {
    throw "Missing </body> in $path"
  }

  $text = [regex]::Replace($text, '</head>', ($style.TrimEnd() + "`r`n  </head>"), 1)

  $bodyClose = $text.LastIndexOf('</body>')
  if ($bodyClose -lt 0) { throw "Could not find </body> in $path" }
  $text = $text.Insert($bodyClose, $footer.TrimEnd() + "`r`n  ")

  [IO.File]::WriteAllText($path, $text, $utf8)
  $script:changed++
}

Write-Output "updated=$changed skipped=$skipped"
