python probe.py push my-dataset b --dry-run --quiet --exclude "._*"
python probe.py push my-dataset b --dry-run --quiet --exclude ._*
python probe.py push my-dataset b --dry-run --quiet --exclude "*.tmp"
python probe.py push my-dataset b --dry-run --quiet --exclude "~$*"
python probe.py push my-dataset b --dry-run --quiet --exclude-from dataset.ignore
