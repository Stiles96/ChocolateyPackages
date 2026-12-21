$Basedir = "WLAN Guest Users";
$AppName = "WLANGuestUsers";
$apikey = $env:CHOCOLATEY_API_KEY

function Read-Xml 
{
    param(
        [Parameter(Mandatory = $true)]
        [string]$FilePath
    )

    if (-not (Test-Path -LiteralPath $FilePath)) {
        throw "File not found: $FilePath"
    }

    try {
        # Use -Raw to preserve encoding and line breaks
        $content = Get-Content -LiteralPath $FilePath -Raw
        [xml]$doc = $content
        return $doc
    }
    catch {
        throw "Failed to read or parse XML file '$FilePath': $($_.Exception.Message)"
    }
}

function Write-XML
{
    param(
        [Parameter(Mandatory = $true)]
        [string]$FilePath,
        [Parameter(Mandatory = $true)]
        [xml]$doc
    )
    if (-not (Test-Path -LiteralPath $FilePath)) {
        throw "File not found: $FilePath"
    }
    try 
    {
        $FilePath = "$PSScriptRoot\$FilePath"
        $doc.Save($FilePath);
    }
    catch {
        throw "Failed to read or parse XML file '$FilePath': $($_.Exception.Message)"
    }
}

cd $PSScriptRoot;
$nuspecfile = $($Basedir + "\" + $AppName + ".nuspec")
$xml = Read-Xml -FilePath $nuspecfile

$currentVersion = $xml.package.metadata.version
$currentnugetpack = $($Basedir + "\" + $AppName + "." + $currentVersion + ".nupkg")
Write-Host "Current version: $currentVersion"

$latestVersion = ((curl "https://wiki.he-it.eu/public-uploads/WLANGuestUsersVersion.txt" -UseBasicParsing).Content).Trim();

if ($latestVersion -ne $currentVersion)
{
    "version=$latestVersion" | Out-File -FilePath $env:GITHUB_OUTPUT -Append -Encoding utf8
    Remove-Item $currentnugetpack -Force -Confirm:$false -ErrorAction SilentlyContinue;
    $xml.package.metadata.version = $latestVersion;
    Write-XML -FilePath $nuspecfile -doc $xml
    $nugetpack = $($Basedir + "\" + $AppName + "." + $latestVersion + ".nupkg")

    choco pack $nuspecfile -out $Basedir

    if ($apikey)
    {
        choco push $nugetpack --source="https://choco.he-it.eu:447/chocolatey" --api-key=$apikey
    }
    else
    {
        ../autopush.ps1 $nugetpack;
    }
}
else
{
    "version=''" | Out-File -FilePath $env:GITHUB_OUTPUT -Append -Encoding utf8
}
