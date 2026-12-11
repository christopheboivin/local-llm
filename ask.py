# /// script
# requires-python = ">=3.12"
# ///
"""Smoke test, run via ./ask.sh "Your question" (stdlib only, uv provides Python)."""
import json
import os
import sys
import urllib.error
import urllib.request

sys.stdout.reconfigure(encoding="utf-8")  # model output may not fit the console codepage

port = os.environ.get("PORT", "8080")
prompt = sys.argv[1] if len(sys.argv) > 1 else "Say hello in one sentence."
url = f"http://localhost:{port}/v1/chat/completions"

req = urllib.request.Request(
    url,
    data=json.dumps({"messages": [{"role": "user", "content": prompt}]}).encode(),
    headers={"Content-Type": "application/json"},
)
try:
    with urllib.request.urlopen(req) as r:
        resp = json.load(r)
except urllib.error.URLError as e:
    sys.exit(f"No answer from {url} ({e.reason}). Is ./serve.sh running?")

print(resp["choices"][0]["message"]["content"])
print(f"\n--- {resp.get('timings', {}).get('predicted_per_second', '?')} tok/s")
