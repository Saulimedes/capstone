#!/usr/bin/env python3
"""Upload CI scan reports to DefectDojo.

usage: upload_to_defectdojo.py TOOL=REPORT [TOOL=REPORT ...]
example: upload_to_defectdojo.py gitleaks=gitleaks.json njsscan=njsscan.sarif semgrep=semgrep.json trivy=trivy.json

environment: DEFECTDOJO_URL, DEFECTDOJO_TOKEN, DEFECTDOJO_ENGAGEMENT_ID
"""
import os
import sys
from datetime import date

import requests

SCAN_TYPES = {
    "gitleaks": "Gitleaks Scan",
    "njsscan": "SARIF",
    "semgrep": "Semgrep JSON Report",
    "trivy": "Trivy Scan",
}

TIMEOUT_SECONDS = 300


def read_config():
    names = ("DEFECTDOJO_URL", "DEFECTDOJO_TOKEN", "DEFECTDOJO_ENGAGEMENT_ID")
    missing = [n for n in names if not os.environ.get(n)]
    if missing:
        sys.exit(f"error: missing environment variables: {', '.join(missing)}")
    return (
        os.environ["DEFECTDOJO_URL"].rstrip("/"),
        os.environ["DEFECTDOJO_TOKEN"],
        os.environ["DEFECTDOJO_ENGAGEMENT_ID"],
    )


def connect(base_url, token):
    """Open an API session and fail fast when the URL or the API key is wrong."""
    session = requests.Session()
    session.headers["Authorization"] = f"Token {token}"
    response = session.get(f"{base_url}/api/v2/user_profile/", timeout=TIMEOUT_SECONDS)
    if response.status_code in (401, 403):
        sys.exit(f"error: DefectDojo rejected the API key ({response.status_code})")
    response.raise_for_status()
    print(f"connected to {base_url} as {response.json()['user']['username']}")
    return session


def ci_metadata():
    """Optional import fields taken from the GitLab CI environment."""
    fields = {
        "branch_tag": "CI_COMMIT_REF_NAME",
        "commit_hash": "CI_COMMIT_SHA",
        "build_id": "CI_PIPELINE_ID",
        "source_code_management_uri": "CI_PROJECT_URL",
    }
    return {field: os.environ[var] for field, var in fields.items() if os.environ.get(var)}


def upload(session, base_url, engagement, tool, path):
    """Import one report. Returns True when DefectDojo accepted it."""
    scan_type = SCAN_TYPES[tool]
    if not os.path.isfile(path):
        print(f"skip {tool}: {path} not found")
        return True
    data = {
        "scan_type": scan_type,
        "engagement": engagement,
        "test_title": tool,
        "scan_date": date.today().isoformat(),
        "active": "true",
        "verified": "false",
        "close_old_findings": "true",
        **ci_metadata(),
    }
    with open(path, "rb") as report:
        response = session.post(
            f"{base_url}/api/v2/import-scan/",
            data=data,
            files={"file": report},
            timeout=TIMEOUT_SECONDS,
        )
    if not response.ok:
        print(f"error: {tool} upload failed ({response.status_code}): {response.text[:300]}")
        return False
    print(f"uploaded {tool} ({scan_type}) from {path}: HTTP {response.status_code}")
    return True


def parse_args(argv):
    if not argv:
        sys.exit(__doc__)
    pairs = []
    for arg in argv:
        tool, sep, path = arg.partition("=")
        if not sep or tool not in SCAN_TYPES:
            sys.exit(f"error: expected TOOL=REPORT with TOOL in {sorted(SCAN_TYPES)}, got '{arg}'")
        pairs.append((tool, path))
    return pairs


def main(argv):
    pairs = parse_args(argv)
    base_url, token, engagement = read_config()
    session = connect(base_url, token)
    results = [upload(session, base_url, engagement, tool, path) for tool, path in pairs]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
