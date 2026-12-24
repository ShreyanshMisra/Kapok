#!/usr/bin/env python3
"""One-off: fill users/{uid}.teamIds from the memberIds of active teams.

Before 1.0.0+6 a profile recorded only the last team joined, so someone in
two teams was missing from the member list of the first. New joins maintain
teamIds; this adds it to existing profiles.

Uses your `firebase login` OAuth token (project owner/editor), which bypasses
security rules. Dry run by default. Only the teamIds field is written.

Usage:
    python3 firebase/backfill_team_ids.py            # dry run
    python3 firebase/backfill_team_ids.py --apply    # write
"""
import json
import os
import sys
import urllib.parse
import urllib.request
from collections import defaultdict

PROJECT = "build-kapok"
BASE = f"https://firestore.googleapis.com/v1/projects/{PROJECT}/databases/(default)/documents"
APPLY = "--apply" in sys.argv


def token():
    cfg = os.path.expanduser("~/.config/configstore/firebase-tools.json")
    with open(cfg) as f:
        return json.load(f)["tokens"]["access_token"]


TOKEN = token()


def call(method, url, body=None):
    req = urllib.request.Request(
        url, method=method,
        data=json.dumps(body).encode() if body is not None else None,
        headers={"Authorization": f"Bearer {TOKEN}", "Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req) as r:
        return json.load(r)


def documents(collection):
    page = None
    while True:
        url = f"{BASE}/{collection}?pageSize=300" + (f"&pageToken={page}" if page else "")
        res = call("GET", url)
        yield from res.get("documents", [])
        page = res.get("nextPageToken")
        if not page:
            return


def strings(fields, key):
    values = fields.get(key, {}).get("arrayValue", {}).get("values", [])
    return [v["stringValue"] for v in values if "stringValue" in v]


teams_of = defaultdict(set)
for doc in documents("teams"):
    fields = doc.get("fields", {})
    if not fields.get("isActive", {}).get("booleanValue", True):
        continue
    team_id = doc["name"].rsplit("/", 1)[-1]
    leader = fields.get("leaderId", {}).get("stringValue")
    for uid in {*strings(fields, "memberIds"), *([leader] if leader else [])}:
        teams_of[uid].add(team_id)

changed = 0
for doc in documents("users"):
    uid = doc["name"].rsplit("/", 1)[-1]
    current = strings(doc.get("fields", {}), "teamIds")
    missing = sorted(teams_of[uid] - set(current))
    if not missing:
        continue
    changed += 1
    print(f"{'update' if APPLY else 'would update'} users/{uid}: add {', '.join(missing)}")
    if APPLY:
        # The precondition fails if the profile changed since it was read.
        query = urllib.parse.urlencode({
            "updateMask.fieldPaths": "teamIds",
            "currentDocument.updateTime": doc["updateTime"],
        })
        call("PATCH", f"https://firestore.googleapis.com/v1/{doc['name']}?{query}", {
            "fields": {"teamIds": {"arrayValue": {"values": [
                {"stringValue": t} for t in [*current, *missing]]}}}
        })

print(f"\n{changed} profiles {'updated' if APPLY else 'to update'}")
if not APPLY:
    print("Dry run. Re-run with --apply to write.")
