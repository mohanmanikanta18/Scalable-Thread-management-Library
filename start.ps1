param(
    [string]$BindHost = "127.0.0.1",
    [int]$Port = 8000
)

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$contentTypes = @{
    ".css" = "text/css; charset=utf-8"
    ".html" = "text/html; charset=utf-8"
    ".js" = "application/javascript; charset=utf-8"
    ".json" = "application/json; charset=utf-8"
    ".png" = "image/png"
    ".svg" = "image/svg+xml"
    ".txt" = "text/plain; charset=utf-8"
}

function Send-Response {
    param(
        [Parameter(Mandatory = $true)]
        [System.Net.Sockets.NetworkStream]$Stream,
        [Parameter(Mandatory = $true)]
        [int]$StatusCode,
        [Parameter(Mandatory = $true)]
        [string]$StatusText,
        [Parameter(Mandatory = $true)]
        [string]$ContentType,
        [byte[]]$Body = @(),
        [bool]$SendBody = $true
    )

    $writer = New-Object System.IO.StreamWriter($Stream, [System.Text.Encoding]::ASCII, 1024, $true)
    $writer.NewLine = "`r`n"
    $writer.WriteLine("HTTP/1.1 $StatusCode $StatusText")
    $writer.WriteLine("Content-Type: $ContentType")
    $writer.WriteLine("Content-Length: $($Body.Length)")
    $writer.WriteLine("Connection: close")
    $writer.WriteLine()
    $writer.Flush()

    if ($SendBody -and $Body.Length -gt 0) {
        $Stream.Write($Body, 0, $Body.Length)
        $Stream.Flush()
    }
}

function Send-TextResponse {
    param(
        [Parameter(Mandatory = $true)]
        [System.Net.Sockets.NetworkStream]$Stream,
        [Parameter(Mandatory = $true)]
        [int]$StatusCode,
        [Parameter(Mandatory = $true)]
        [string]$StatusText,
        [Parameter(Mandatory = $true)]
        [string]$Body,
        [bool]$SendBody = $true
    )

    $bytes = [System.Text.Encoding]::UTF8.GetBytes($Body)
    Send-Response -Stream $Stream -StatusCode $StatusCode -StatusText $StatusText -ContentType "text/plain; charset=utf-8" -Body $bytes -SendBody $SendBody
}

function Resolve-RequestPath {
    param(
        [Parameter(Mandatory = $true)]
        [string]$RequestPath
    )

    if ([string]::IsNullOrWhiteSpace($RequestPath) -or $RequestPath -eq "/") {
        $RequestPath = "/index.html"
    }

    $trimmed = $RequestPath.TrimStart('/').Replace('/', [System.IO.Path]::DirectorySeparatorChar)
    $candidate = [System.IO.Path]::GetFullPath((Join-Path $root $trimmed))
    $rootPath = [System.IO.Path]::GetFullPath($root)

    if (-not $candidate.StartsWith($rootPath, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $null
    }

    return $candidate
}

$address = [System.Net.IPAddress]::Parse($BindHost)
$listener = [System.Net.Sockets.TcpListener]::new($address, $Port)

try {
    $listener.Start()
    Write-Host "Serving ThreadMaster at http://${BindHost}:$Port/index.html"
    Write-Host "Press Ctrl+C to stop the server."

    while ($true) {
        $client = $listener.AcceptTcpClient()

        try {
            $stream = $client.GetStream()
            $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::ASCII, $false, 1024, $true)

            $requestLine = $reader.ReadLine()
            if ([string]::IsNullOrWhiteSpace($requestLine)) {
                continue
            }

            while (($headerLine = $reader.ReadLine()) -ne $null -and $headerLine.Length -gt 0) {
            }

            $parts = $requestLine.Split(' ')
            if ($parts.Length -lt 2) {
                Send-TextResponse -Stream $stream -StatusCode 400 -StatusText "Bad Request" -Body "Bad Request"
                continue
            }

            $method = $parts[0].ToUpperInvariant()
            $requestPath = [System.Uri]::UnescapeDataString($parts[1])
            $sendBody = $method -ne "HEAD"

            if ($method -ne "GET" -and $method -ne "HEAD") {
                Send-TextResponse -Stream $stream -StatusCode 405 -StatusText "Method Not Allowed" -Body "Method Not Allowed" -SendBody $sendBody
                continue
            }

            $resolvedPath = Resolve-RequestPath -RequestPath $requestPath
            if (-not $resolvedPath) {
                Send-TextResponse -Stream $stream -StatusCode 403 -StatusText "Forbidden" -Body "Forbidden" -SendBody $sendBody
                continue
            }

            if (-not (Test-Path -LiteralPath $resolvedPath -PathType Leaf)) {
                Send-TextResponse -Stream $stream -StatusCode 404 -StatusText "Not Found" -Body "Not Found" -SendBody $sendBody
                continue
            }

            $extension = [System.IO.Path]::GetExtension($resolvedPath).ToLowerInvariant()
            $contentType = $contentTypes[$extension]
            if (-not $contentType) {
                $contentType = "application/octet-stream"
            }

            $bytes = [System.IO.File]::ReadAllBytes($resolvedPath)
            Send-Response -Stream $stream -StatusCode 200 -StatusText "OK" -ContentType $contentType -Body $bytes -SendBody $sendBody
        }
        catch {
            if ($stream) {
                Send-TextResponse -Stream $stream -StatusCode 500 -StatusText "Internal Server Error" -Body "Internal Server Error"
            }
        }
        finally {
            if ($reader) {
                $reader.Dispose()
            }
            if ($stream) {
                $stream.Dispose()
            }
            $client.Close()
        }
    }
}
catch {
    Write-Error $_
    exit 1
}
finally {
    if ($listener) {
        $listener.Stop()
    }
}
