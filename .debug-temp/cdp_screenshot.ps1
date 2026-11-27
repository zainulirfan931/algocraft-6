$uri = [Uri]'ws://127.0.0.1:64049/devtools/page/5417E0A672E818EB8EC2C9A6A7C2795F'
$ws = [System.Net.WebSockets.ClientWebSocket]::new()
$ws.ConnectAsync($uri, [Threading.CancellationToken]::None).GetAwaiter().GetResult() | Out-Null
$msg = '{"id":2,"method":"Page.captureScreenshot","params":{"format":"png"}}'
$bytes = [Text.Encoding]::UTF8.GetBytes($msg)
$ws.SendAsync([ArraySegment[byte]]::new($bytes), [System.Net.WebSockets.WebSocketMessageType]::Text, $true, [Threading.CancellationToken]::None).GetAwaiter().GetResult() | Out-Null
$ms = [IO.MemoryStream]::new()
$buffer = New-Object byte[] 131072
do {
  $r = $ws.ReceiveAsync([ArraySegment[byte]]::new($buffer), [Threading.CancellationToken]::None).GetAwaiter().GetResult()
  $ms.Write($buffer, 0, $r.Count)
} while (-not $r.EndOfMessage)
$json = [Text.Encoding]::UTF8.GetString($ms.ToArray()) | ConvertFrom-Json
$out = 'D:\game irfan\debug_browser.png'
[IO.File]::WriteAllBytes($out, [Convert]::FromBase64String($json.result.data))
"Saved $out ($((Get-Item $out).Length) bytes)"
$ws.Dispose()
