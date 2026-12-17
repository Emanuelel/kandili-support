#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
git diff --check
git diff --cached --check
python3 - <<'PY'
from pathlib import Path
for page in Path('.').glob('*.html'):
    html=page.read_text()
    for term in ['<h1','</html>','mailto:selene.app.studio@outlook.com','viewport']:
        assert term in html, (page,term)
    if page.name=='privacy.html' or not Path('privacy.html').exists():
        for term in ['PostHog','Anthropic','RevenueCat','1.0.2','Ask permission','Share usage data','orthocal.info','Upstash','Vercel','Apple','deletion']:
            assert term in html, f'Restore {term} disclosure on {page}'
        assert '<script' not in html
PY
test -s privacy.html
if [[ -n "${OTHER_POLICY:-}" ]]; then cmp privacy.html "$OTHER_POLICY"; fi
