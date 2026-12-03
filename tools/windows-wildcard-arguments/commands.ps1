# Each command is traced before it runs, so the log shows it as typed.
Set-PSDebug -Trace 1
python probe.py push my-dataset b --dry-run --quiet --exclude "._*"
python probe.py push my-dataset b --dry-run --quiet --exclude '._*'
python probe.py push my-dataset b --dry-run --quiet --exclude ._*
python probe.py push my-dataset b --dry-run --quiet --exclude ".DS_Store" --exclude "._*"
python probe.py push my-dataset b --dry-run --quiet --exclude "*.tmp"
python probe.py push my-dataset b --dry-run --quiet --exclude '*.tmp'
python probe.py push my-dataset b --dry-run --quiet --exclude "~$*"
python probe.py push my-dataset b --dry-run --quiet --exclude '~$*'
python probe.py push my-dataset b --dry-run --quiet --exclude "**/*.tmp"
python probe.py push my-dataset b --dry-run --quiet --exclude "sub-01/*.tmp"
python probe.py push my-dataset b --dry-run --quiet --exclude-from dataset.ignore
python probe.py push .\my-dataset b --dry-run --quiet --exclude-from .\dataset.ignore --prefix data/v1
python probe.py push my-dataset b --dry-run --exclude-from dataset.ignore
Write-Host "exit status: $LASTEXITCODE"
python probe.py push my-dataset b `
    --exclude-from dataset.ignore `
    --dry-run --quiet
python probe.py push . b --dry-run --quiet --exclude "*.tmp"
Write-Host "exit status: $LASTEXITCODE"
Set-PSDebug -Off
