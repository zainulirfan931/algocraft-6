$uri = [Uri]'ws://127.0.0.1:64049/devtools/page/5417E0A672E818EB8EC2C9A6A7C2795F'
$ws = [System.Net.WebSockets.ClientWebSocket]::new()
$ws.ConnectAsync($uri, [Threading.CancellationToken]::None).GetAwaiter().GetResult()
$expr = "JSON.stringify({title:document.title, p:document.querySelector('p[aria-hidden]')?.textContent?.slice(0,2000), glass:!!document.querySelector('flt-glass-pane'), scene:!!document.querySelector('flt-glass-pane')?.shadowRoot?.querySelector('flt-scene-host')})"
$msg = @{ id = 1; method = 'Runtime.evaluate'; params = @{ expression = $expr; returnByValue = $true } } | ConvertTo-Json -Depth 6 -Compress
$bytes = [Text.Encoding]::UTF8.GetBytes($msg)
$ws.SendAsync([ArraySegment[byte]]::new($bytes), [System.Net.WebSockets.WebSocketMessageType]::Text, $true, [Threading.CancellationToken]::None).GetAwaiter().GetResult()
$buffer = New-Object byte[] 65536
$result = $ws.ReceiveAsync([ArraySegment[byte]]::new($buffer), [Threading.CancellationToken]::None).GetAwaiter().GetResult()
[Text.Encoding]::UTF8.GetString($buffer, 0, $result.Count)
$ws.Dispose()
