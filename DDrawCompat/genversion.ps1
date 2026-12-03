Param ($VersionFile)

Try {
    $VersionString = git describe --tags --dirty --match v[0-9]*
}
Catch [System.Management.Automation.CommandNotFoundException] {
    Write-Host 'warning: Git was not found in the system PATH. Version info will be missing from the DLL.'
}

If ( ($VersionString -is [String]) -and ($VersionString -match '^v[0-9]+\.[0-9]+\.[0-9]+(-.*)?$') ) {
    $VersionNumber = $VersionString.Split('-', 2)[0].Substring(1).Replace('.', ',') + ",0"
}
Else {
    $VersionString = 'unknown'
    $VersionNumber = '0,0,0,0'
}

$FileContent = @"
#define VERSION_NUMBER $VersionNumber
#define VERSION_STRING "$VersionString"
"@

$VersionFile = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($VersionFile)
$Utf8 = [System.Text.UTF8Encoding]::new($false)
$Bytes = $Utf8.GetBytes($FileContent + [Environment]::NewLine)
$Unchanged = $false
If ([System.IO.File]::Exists($VersionFile)) {
    $Previous = [System.IO.File]::ReadAllBytes($VersionFile)
    $Unchanged = [Convert]::ToBase64String($Previous) -ceq [Convert]::ToBase64String($Bytes)
}

If ($Unchanged) {
    Write-Host "Version: $VersionString (same as previous build)"
}
Else {
    [System.IO.File]::WriteAllBytes($VersionFile, $Bytes)
    Write-Host "Version: $VersionString (updated, UTF-8)"
}
