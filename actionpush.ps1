param(
    [string]$Path,
    [string]$ApiKey
)
#Write-Host "Packing and pushing from $PSScriptRoot";
choco push $path --source="https://push.chocolatey.org" --api-key=$ApiKey
choco push $path --source="https://choco.he-it.eu:447" --api-key=$ApiKey