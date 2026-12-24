<#
.SYNOPSIS
Writes repo.json, the listing Dalamud reads, from the latest release of each plugin in plugins.json.
.DESCRIPTION
Any problem stops the script before repo.json is touched, so a plugin never drops out of the listing by accident.
Needs PowerShell 7. Set GH_TOKEN to raise GitHub's limit on requests.
#>
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$headers = @{ Accept = 'application/vnd.github+json' }
if ($env:GH_TOKEN) { $headers.Authorization = "Bearer $env:GH_TOKEN" }

function Get-AssetUrl($release, [string] $pattern, [string] $repo) {
    $found = @($release.assets | Where-Object name -Like $pattern)
    if ($found.Count -ne 1) {
        throw "${repo}: release $($release.tag_name) must have exactly one $pattern, but has $($found.Count)."
    }
    $found[0].browser_download_url
}

$listing = foreach ($plugin in Get-Content -Raw "$PSScriptRoot/plugins.json" | ConvertFrom-Json) {
    $repo = $plugin.repo
    $release = Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -Headers $headers
    $zip = Get-AssetUrl $release 'latest.zip' $repo

    # Downloaded without the token, as players have none: a private repository fails here.
    $manifest = (Invoke-WebRequest (Get-AssetUrl $release '*.json' $repo)).Content
    if ($manifest -is [byte[]]) { $manifest = [Text.Encoding]::UTF8.GetString($manifest) }
    $entry = $manifest | ConvertFrom-Json -AsHashtable
    foreach ($field in 'Name', 'InternalName', 'AssemblyVersion', 'DalamudApiLevel') {
        if (-not $entry[$field]) { throw "${repo}: the manifest has no $field." }
    }

    $icon = "https://raw.githubusercontent.com/$repo/$($release.tag_name)/$($plugin.icon)"
    $null = Invoke-WebRequest $icon -Method Head

    $entry.RepoUrl = "https://github.com/$repo"
    $entry.IconUrl = $icon
    $entry.DownloadLinkInstall = $zip
    $entry.DownloadLinkUpdate = $zip
    $entry.LastUpdate = ([DateTimeOffset] $release.published_at).ToUnixTimeSeconds()
    # Dalamud shows the changelog as plain text.
    $entry.Changelog = ("$($release.body)" -replace '(?m)^#+\s*' -replace '\*\*').Trim()

    Write-Host "$($entry.Name) $($entry.AssemblyVersion)"
    $entry
}

$listing = @($listing | Sort-Object { $_.InternalName })
$twice = @($listing | Group-Object { $_.InternalName } | Where-Object Count -GT 1)
if ($twice) { throw "Listed more than once: $($twice.Name -join ', ')" }

$json = (ConvertTo-Json $listing -Depth 10) -replace "`r`n", "`n"
[IO.File]::WriteAllText("$PSScriptRoot/repo.json", "$json`n")
