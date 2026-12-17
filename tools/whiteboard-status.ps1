param(
    [ValidatePattern('^[A-Z]+-[0-9]{3,}$')]
    [string]$Task
)

# Laptop only. Output the minimum Fight fields and never echo network errors.
$ErrorActionPreference = 'Stop'
$url = $env:WHITEBOARD_URL
$key = $env:WHITEBOARD_TOKEN
if (-not $url -or -not $key) {
    $url = [Environment]::GetEnvironmentVariable('WHITEBOARD_URL', 'User')
    $key = [Environment]::GetEnvironmentVariable('WHITEBOARD_TOKEN', 'User')
}
if (-not $url -or -not $key) { throw 'Shared WhiteBoard configuration missing.' }
$uri = $null
if (-not [Uri]::TryCreate($url, [UriKind]::Absolute, [ref]$uri) -or
    $uri.Scheme -notin @('https','http') -or $uri.IsLoopback -or $uri.UserInfo -or $uri.Query -or $uri.Fragment) {
    throw 'Expected the configured shared WhiteBoard endpoint.'
}
try {
    $board = Invoke-RestMethod -Uri ($url.TrimEnd('/') + '/api/board') -Method Get -Headers @{
        Authorization = "Bearer $key"
    } -MaximumRedirection 0 -TimeoutSec 10
} catch {
    throw 'Shared WhiteBoard read failed. Check connectivity and credentials locally.'
}
if ($board.PSObject.Properties.Name -notcontains 'tasks') { throw 'Unexpected WhiteBoard response.' }
$cards = @($board.tasks | Where-Object { $_.project -eq 'Fight' -and $_.id -match '^fight-[a-z]+-[0-9]{3,}$' })
if ($Task) {
    $id = 'fight-' + $Task.ToLowerInvariant()
    $card = @($cards | Where-Object { $_.id -eq $id })
    if ($card.Count -ne 1) { throw 'Expected exactly one matching Fight card.' }
    $card | Select-Object id, status, answer
} else {
    Write-Output "Fight cards: $($cards.Count)"
    $cards | Select-Object id, status, @{Name='answered'; Expression={ [bool]$_.answer }}
}
