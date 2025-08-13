param(
    [ValidateSet('linux-arm','linux-arm64')][string]$Runtime = 'linux-arm64',
    [string]$Project = 'src/MoveoArm/MoveoArm.csproj',
    [string]$Configuration = 'Release',
    [string]$Output = 'publish',
    [string]$PiHost = 'pi@harry.local',
    [string]$PiDir = '~/moveo',
    [switch]$RunAfterDeploy
)

function Write-Log { param([string]$m,[string]$l='INFO'); $t=Get-Date -Format 'yyyy-MM-dd HH:mm:ss'; Write-Host "[$t] [$l] $m" }

$dest = Join-Path $Output $Runtime
Write-Log "Publish $Project voor $Runtime naar $dest"
dotnet publish $Project -c $Configuration -r $Runtime --self-contained true -p:PublishSingleFile=true -o $dest
if ($LASTEXITCODE -ne 0) { Write-Log 'Publish mislukt' 'ERROR'; exit 1 }

Write-Log "Kopieer naar $PiHost:$PiDir"
ssh $PiHost "mkdir -p $PiDir" | Out-Null
scp -r "$dest/*" "$PiHost:$PiDir/"
if ($LASTEXITCODE -ne 0) { Write-Log 'Kopieer mislukt' 'ERROR'; exit 1 }

Write-Log 'Maak uitvoerbaar en draai rechten setten'
ssh $PiHost "chmod +x $PiDir/MoveoArm || true"

if ($RunAfterDeploy) {
    Write-Log 'Start applicatie op de Pi'
    ssh $PiHost "cd $PiDir && ./MoveoArm"
}
