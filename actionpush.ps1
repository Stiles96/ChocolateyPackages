param(
    [string]$Path,
    [string]$ApiKey
)
#Write-Host "Packing and pushing from $PSScriptRoot";
choco push $path --source="https://push.chocolatey.org" --api-key=$ApiKey
try
{
    choco push $path --source="https://choco.he-it.eu:447/chocolatey" --api-key=$ApiKey
}
catch
{
    Write-Host "Failed to push package to choco.he-it.eu: $($_.Exception.Message)"
}
