# ============================================================================
# BrewLedger Proof of Concept - Local HTTP Server Runner
# Polytechnic University of the Philippines - Open University System
# Master of Science in Information Technology (MSIT) - Team Ikigai
# ============================================================================

$port = 8080
$prefix = "http://localhost:$port/"
$folder = $PSScriptRoot

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "  ☕ BrewLedger TO-BE Polyglot Architecture Proof of Concept" -ForegroundColor Yellow
Write-Host "  PUP Open University System - MSIT - AODB (Team Ikigai)" -ForegroundColor Green
Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "Serving files from: $folder" -ForegroundColor Gray
Write-Host "Starting HTTP server at: $prefix" -ForegroundColor Yellow

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)

try {
    $listener.Start()
} catch {
    Write-Host "Port $port may already be in use or requires elevation. Opening index.html directly..." -ForegroundColor Red
    Start-Process (Join-Path $folder "index.html")
    exit
}

# Automatically open browser
Start-Process $prefix

Write-Host "`nServer is actively running! Press Ctrl+C in this console to stop." -ForegroundColor Green
Write-Host "Available at: $prefix`n" -ForegroundColor White

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        $rawUrl = $request.Url.LocalPath.TrimStart('/')
        if ([string]::IsNullOrWhiteSpace($rawUrl) -or $rawUrl -eq "/") {
            $rawUrl = "index.html"
        }

        $filePath = Join-Path $folder $rawUrl

        if (Test-Path $filePath -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($filePath)
            
            # MIME types
            $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
            switch ($ext) {
                ".html"   { $response.ContentType = "text/html; charset=utf-8" }
                ".json"   { $response.ContentType = "application/json; charset=utf-8" }
                ".sql"    { $response.ContentType = "text/plain; charset=utf-8" }
                ".cypher" { $response.ContentType = "text/plain; charset=utf-8" }
                ".css"    { $response.ContentType = "text/css" }
                ".js"     { $response.ContentType = "application/javascript" }
                Default   { $response.ContentType = "application/octet-stream" }
            }

            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $response.StatusCode = 404
            $errBytes = [System.Text.Encoding]::UTF8.GetBytes("404 - File Not Found: $rawUrl")
            $response.OutputStream.Write($errBytes, 0, $errBytes.Length)
        }

        $response.OutputStream.Close()
    }
} finally {
    $listener.Stop()
    $listener.Close()
    Write-Host "Server stopped." -ForegroundColor Yellow
}
