$uri = [Uri]'ws://127.0.0.1:64049/devtools/page/5417E0A672E818EB8EC2C9A6A7C2795F'
$ws = [System.Net.WebSockets.ClientWebSocket]::new()
$ws.ConnectAsync($uri, [Threading.CancellationToken]::None).GetAwaiter().GetResult() | Out-Null
foreach ($m in @('{"id":1,"method":"Runtime.enable"}','{"id":2,"method":"Log.enable"}','{"id":3,"method":"Page.enable"}','{"id":4,"method":"Page.reload","params":{"ignoreCache":true}}')) {
  $b = [Text.Encoding]::UTF8.GetBytes($m)
  $ws.SendAsync([ArraySegment[byte]]::new($b), [System.Net.WebSockets.WebSocketMessageType]::Text, $true, [Threading.CancellationToken]::None).GetAwaiter().GetResult() | Out-Null
}
$cts = [Threading.CancellationTokenSource]::new(12000)
$lines = [Collections.Generic.List[string]]::new()
$buffer = New-Object byte[] 131072
while (-not $cts.IsCancellationRequested) {
  try {
    $r = $ws.ReceiveAsync([ArraySegment[byte]]::new($buffer), $cts.Token).GetAwaiter().GetResult()
    $text = [Text.Encoding]::UTF8.GetString($buffer, 0, $r.Count)
    if ($text -match 'exceptionThrown|entryAdded|consoleAPICalled') { $lines.Add($text.Substring(0, [Math]::Min(1200, $text.Length))) }
  } catch { break }
}
if ($lines.Count -eq 0) { 'No console errors or exceptions detected during reload.' } else { $lines | ForEach-Object { $_ } }
$ws.Dispose()
