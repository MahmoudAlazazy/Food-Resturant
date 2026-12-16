#!/usr/bin/env python3
"""Rebuild the demo merchants on a running API.

The merchant data itself lives in src/seed/merchants.js, which the API also
uses at boot when the in-memory store is empty. This script only triggers that
same seeding over HTTP, so a manual re-seed and a restart can never drift.

    MADAR_ADMIN_KEY=<admin key> python3 backend/scripts/seed-merchants.py [base-url]
"""
import json
import os
import sys
import urllib.error
import urllib.request

BASE = (sys.argv[1] if len(sys.argv) > 1 else os.environ.get(
    'MADAR_API_BASE', 'https://madar-food-api.onrender.com')).rstrip('/')
KEY = os.environ.get('MADAR_ADMIN_KEY', '')

if not KEY:
    sys.exit('Set MADAR_ADMIN_KEY to the API admin key first.')

request = urllib.request.Request(
    f'{BASE}/api/admin/seed', method='POST', data=b'{}',
    headers={'Content-Type': 'application/json', 'x-admin-key': KEY})
try:
    with urllib.request.urlopen(request, timeout=120) as response:
        print(json.dumps(json.loads(response.read())['data'], indent=1))
except urllib.error.HTTPError as error:
    sys.exit(f'{error.code}: {error.read().decode()[:200]}')
