#!/usr/bin/env python3
"""Firestore rules tests: allow/deny cases for firebase/firestore.rules.

The same cases run in two places:

    python3 firebase/rules_test.py [project-id]
        Through the Firebase Rules API `projects.test` endpoint, with get(),
        exists(), getAfter() and existsAfter() mocked from WORLD. Needs
        `firebase login`. Nothing is read from or written to the database.

    python3 firebase/rules_test.py --emulator
        Against the Firestore emulator, as CI does:
        firebase emulators:exec --only firestore --project demo-kapok \\
            "python3 firebase/rules_test.py --emulator"
"""
import base64
import copy
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request

EMULATOR = "--emulator" in sys.argv
_args = [a for a in sys.argv[1:] if not a.startswith("--")]
PROJECT = _args[0] if _args else ("demo-kapok" if EMULATOR else "build-kapok")
RULES = os.path.join(os.path.dirname(__file__), "firestore.rules")
DB = "/databases/(default)/documents"


def token():
    cfg = os.path.expanduser("~/.config/configstore/firebase-tools.json")
    with open(cfg) as f:
        return json.load(f)["tokens"]["access_token"]


# ---------------- world ----------------
WORLD = {
    "users/admin": {"userRole": "admin"},
    "users/leaderA": {"userRole": "teamLeader", "teamId": "teamA"},
    "users/memberA": {"userRole": "teamMember", "teamId": "teamA"},
    "users/member2A": {"userRole": "teamLeader", "teamId": "teamA"},
    "users/leaderB": {"userRole": "teamLeader", "teamId": "teamB"},
    "users/memberB": {"userRole": "teamMember", "teamId": "teamB"},
    "users/stranger": {"userRole": "teamMember"},
    # Belongs to both teams; teamB is the one they joined last.
    "users/both": {"userRole": "teamMember", "teamId": "teamB", "teamIds": ["teamA", "teamB"]},
    "teams/teamA": {
        "leaderId": "leaderA", "teamCode": "AAAAAA", "isActive": True,
        "memberIds": ["leaderA", "memberA", "member2A"], "taskIds": ["taskA"],
        "teamName": "A",
    },
    "teams/teamB": {
        "leaderId": "leaderB", "teamCode": "BBBBBB", "isActive": True,
        "memberIds": ["leaderB", "memberB", "both"], "taskIds": ["taskB"],
        "teamName": "B",
    },
    "teamCodes/AAAAAA": {"teamId": "teamA"},
    "teamCodes/BBBBBB": {"teamId": "teamB"},
    "tasks/taskA": {"teamId": "teamA", "createdBy": "memberA", "assignedTo": "member2A", "title": "a"},
    "tasks/taskOld": {"teamId": "teamA", "createdBy": "stranger", "assignedTo": "stranger", "title": "old"},
    "tasks/taskOld2": {"teamId": "teamA", "createdBy": "stranger", "assignedTo": "memberA", "title": "old2"},
    "tasks/taskB": {"teamId": "teamB", "createdBy": "memberB", "title": "b"},
}


def mocks(before, after):
    out = []
    paths = set(before) | set(after)
    for p in paths:
        full = f"{DB}/{p}"
        for fn, state in (("get", before), ("exists", before),
                          ("getAfter", after), ("existsAfter", after)):
            present = p in state
            if fn.startswith("exists"):
                out.append({"function": fn, "args": [{"exactValue": full}],
                            "result": {"value": present}})
            elif present:
                out.append({"function": fn, "args": [{"exactValue": full}],
                            "result": {"value": {"data": state[p], "id": p.split("/")[-1]}}})
    # Unknown documents don't exist.
    for fn in ("exists", "existsAfter"):
        out.append({"function": fn, "args": [{"anyValue": {}}], "result": {"value": False}})
    return out


CASES = []


def case(name, expect, uid, method, path, data=None, writes=None, claims=None):
    """writes: extra {path: data|None} applied to the 'after' world (batch).
    claims: custom claims in the caller's token."""
    before = copy.deepcopy(WORLD)
    after = copy.deepcopy(WORLD)
    if method in ("create", "update"):
        after[path] = data
    if method == "delete":
        after.pop(path, None)
    for p, d in (writes or {}).items():
        if d is None:
            after.pop(p, None)
        else:
            after[p] = d
    auth = {"uid": uid, "token": claims or {}} if uid else None
    req = {"auth": auth,
           "path": f"{DB}/{path}", "method": method}
    if data is not None:
        req["resource"] = {"data": data}
    tc = {"expectation": expect, "request": req,
          "functionMocks": mocks(before, after)}
    if path in WORLD:
        tc["resource"] = {"data": WORLD[path]}
    CASES.append((name, tc, writes or {}))


def upd(path, **changes):
    d = copy.deepcopy(WORLD[path])
    for k, v in changes.items():
        if v is None:
            d.pop(k, None)
        else:
            d[k] = v
    return d


A, D = "ALLOW", "DENY"

# --- users ---
case("user reads self", A, "stranger", "get", "users/stranger")
case("member reads teammate", A, "memberA", "get", "users/leaderA")
case("member reads other team's user", D, "memberA", "get", "users/memberB")
case("stranger reads team member", D, "stranger", "get", "users/memberA")
case("admin reads anyone", A, "admin", "get", "users/memberB")
case("leader clears own member's teamId", A, "leaderA", "update", "users/memberA",
     upd("users/memberA", teamId=None))
case("leader clears other team's user teamId", D, "leaderA", "update", "users/memberB",
     upd("users/memberB", teamId=None))
case("leader sets own member's specialty role", A, "leaderA", "update", "users/memberA",
     upd("users/memberA", role="Medical"))
case("leader changes member's userRole", D, "leaderA", "update", "users/memberA",
     upd("users/memberA", userRole="admin"))
case("user edits own profile", A, "memberA", "update", "users/memberA",
     upd("users/memberA", name="New"))
case("user creates own doc", A, "newbie", "create", "users/newbie", {"userRole": "teamMember"})
case("user creates someone else's doc", D, "newbie", "create", "users/other", {"userRole": "teamMember"})

# Admin can't be self-assigned.
case("user signs up as admin", D, "newbie", "create", "users/newbie", {"userRole": "admin"})
case("user makes themselves admin", D, "memberA", "update", "users/memberA",
     upd("users/memberA", userRole="admin"))
case("user switches to team leader", A, "memberA", "update", "users/memberA",
     upd("users/memberA", userRole="teamLeader"))
case("admin edits own profile", A, "admin", "update", "users/admin",
     upd("users/admin", name="Root"))
case("admin claim reads anyone", A, "stranger", "get", "users/memberB",
     claims={"admin": True})

# Members of several teams.
case("teammate reads member whose current team is another", A, "memberA", "get", "users/both")
case("stranger reads member of several teams", D, "stranger", "get", "users/both")
case("leader sets specialty of member of several teams", A, "leaderA", "update", "users/both",
     upd("users/both", role="Medical"))
case("leader removes member from a non-current team", A, "leaderA", "update", "users/both",
     upd("users/both", teamIds=["teamB"], removedFromTeam="teamA"))
case("leader removes member from their current team", A, "leaderB", "update", "users/both",
     upd("users/both", teamId=None, teamIds=["teamA"], removedFromTeam="teamB"))
case("leader removes member from another leader's team", D, "leaderA", "update", "users/both",
     upd("users/both", teamId=None, teamIds=["teamA"], removedFromTeam="teamB"))
case("leader removes member from more than their team", D, "leaderA", "update", "users/both",
     upd("users/both", teamIds=[], removedFromTeam="teamA"))
case("leader moves member to another team", D, "leaderA", "update", "users/memberA",
     upd("users/memberA", teamId="teamB", removedFromTeam="teamA"))
case("leader adds a team to a member", D, "leaderA", "update", "users/both",
     upd("users/both", teamIds=["teamB", "teamC"], removedFromTeam="teamA"))
case("admin detaches member when deleting a team", A, "admin", "update", "users/both",
     upd("users/both", teamId=None, teamIds=["teamA"], removedFromTeam="teamB"))

# --- teams: read ---
case("member reads team", A, "memberA", "get", "teams/teamA")
case("stranger reads team", D, "stranger", "get", "teams/teamA")
case("other leader reads team", D, "leaderB", "get", "teams/teamA")

# --- team codes ---
case("stranger looks up code", A, "stranger", "get", "teamCodes/AAAAAA")
case("stranger lists codes", D, "stranger", "list", "teamCodes/AAAAAA")
case("leader backfills own code", A, "leaderA", "create", "teamCodes/AAAAAA",
     {"teamId": "teamA"})
case("stranger forges code for teamA", D, "stranger", "create", "teamCodes/ZZZZZZ",
     {"teamId": "teamA"})
case("code doc can't be repointed", D, "leaderA", "update", "teamCodes/AAAAAA",
     {"teamId": "teamB"})

# --- teams: create ---
new_team = {"leaderId": "stranger", "teamCode": "NEWNEW", "isActive": True,
            "memberIds": ["stranger"], "taskIds": [], "teamName": "N"}
case("create team with reserved code", A, "stranger", "create", "teams/teamN", new_team,
     writes={"teamCodes/NEWNEW": {"teamId": "teamN"}})
case("create team without code doc", D, "stranger", "create", "teams/teamN", new_team)
case("create team for someone else", D, "stranger", "create", "teams/teamN",
     dict(new_team, leaderId="leaderA", memberIds=["leaderA"]),
     writes={"teamCodes/NEWNEW": {"teamId": "teamN"}})
case("create team pre-filled with members", D, "stranger", "create", "teams/teamN",
     dict(new_team, memberIds=["stranger", "memberA"]),
     writes={"teamCodes/NEWNEW": {"teamId": "teamN"}})
case("code doc + team in one batch", A, "stranger", "create", "teamCodes/NEWNEW",
     {"teamId": "teamN"}, writes={"teams/teamN": new_team})

# --- teams: join ---
joined = upd("teams/teamA", memberIds=["leaderA", "memberA", "member2A", "stranger"])
case("join with correct code", A, "stranger", "update", "teams/teamA", joined,
     writes={"users/stranger": dict(WORLD["users/stranger"], teamId="teamA", joinCode="AAAAAA")})
case("join with wrong code", D, "stranger", "update", "teams/teamA", joined,
     writes={"users/stranger": dict(WORLD["users/stranger"], teamId="teamA", joinCode="BBBBBB")})
case("join without code", D, "stranger", "update", "teams/teamA", joined)
case("join adds someone else too", D, "stranger", "update", "teams/teamA",
     upd("teams/teamA", memberIds=["leaderA", "memberA", "member2A", "stranger", "memberB"]),
     writes={"users/stranger": dict(WORLD["users/stranger"], joinCode="AAAAAA")})

# --- teams: leader / leave / transfer ---
case("leader renames own team", A, "leaderA", "update", "teams/teamA",
     upd("teams/teamA", teamName="A2"))
case("leader renames other team", D, "leaderA", "update", "teams/teamB",
     upd("teams/teamB", teamName="pwned"))
case("leader closes own team", A, "leaderA", "update", "teams/teamA",
     upd("teams/teamA", isActive=False))
case("leader removes member", A, "leaderA", "update", "teams/teamA",
     upd("teams/teamA", memberIds=["leaderA", "member2A"]))
case("leader force-adds a member", D, "leaderA", "update", "teams/teamA",
     upd("teams/teamA", memberIds=["leaderA", "memberA", "member2A", "memberB"]))
case("leader changes teamCode", D, "leaderA", "update", "teams/teamA",
     upd("teams/teamA", teamCode="XXXXXX"))
case("member leaves", A, "memberA", "update", "teams/teamA",
     upd("teams/teamA", memberIds=["leaderA", "member2A"]))
case("member removes someone else", D, "memberA", "update", "teams/teamA",
     upd("teams/teamA", memberIds=["leaderA", "memberA"]))
case("transfer to member with leader role", A, "leaderA", "update", "teams/teamA",
     upd("teams/teamA", leaderId="member2A"))
case("transfer to member without leader role", D, "leaderA", "update", "teams/teamA",
     upd("teams/teamA", leaderId="memberA"))
case("member adds taskId", A, "memberA", "update", "teams/teamA",
     upd("teams/teamA", taskIds=["taskA", "taskN"]))
case("stranger adds taskId", D, "stranger", "update", "teams/teamA",
     upd("teams/teamA", taskIds=["taskA", "taskN"]))
case("leader deletes own team", A, "leaderA", "delete", "teams/teamA")
case("leader deletes other team", D, "leaderA", "delete", "teams/teamB")

# --- tasks ---
case("member reads team task", A, "memberA", "get", "tasks/taskA")
case("stranger reads task", D, "stranger", "get", "tasks/taskA")
case("other leader reads task", D, "leaderB", "get", "tasks/taskA")
case("admin reads task", A, "admin", "get", "tasks/taskB")
case("member creates task in own team", A, "memberA", "create", "tasks/taskN",
     {"teamId": "teamA", "createdBy": "memberA", "title": "n"})
case("stranger creates task in team", D, "stranger", "create", "tasks/taskN",
     {"teamId": "teamA", "createdBy": "stranger", "title": "n"})
case("create task as someone else", D, "memberA", "create", "tasks/taskN",
     {"teamId": "teamA", "createdBy": "member2A", "title": "n"})
case("assignee completes task", A, "member2A", "update", "tasks/taskA",
     upd("tasks/taskA", status="completed"))
case("leader edits team task", A, "leaderA", "update", "tasks/taskA",
     upd("tasks/taskA", title="x"))
case("other leader edits task", D, "leaderB", "update", "tasks/taskA",
     upd("tasks/taskA", title="pwned"))
case("creator moves task to other team", D, "memberA", "update", "tasks/taskA",
     upd("tasks/taskA", teamId="teamB"))
case("creator anonymizes own task", A, "memberA", "update", "tasks/taskA",
     upd("tasks/taskA", createdBy="deleted_user"))
case("assignee rewrites createdBy", D, "member2A", "update", "tasks/taskA",
     upd("tasks/taskA", createdBy="member2A"))
case("leader unassigns member", A, "leaderA", "update", "tasks/taskA",
     upd("tasks/taskA", assignedTo=None))
case("other leader deletes task", D, "leaderB", "delete", "tasks/taskA")
case("leader deletes team task", A, "leaderA", "delete", "tasks/taskA")
case("creator deletes own task", A, "memberA", "delete", "tasks/taskA")
# Delete Team removes the tasks in the same commit as the team.
case("leader deletes task together with its team", A, "leaderA", "delete", "tasks/taskA",
     writes={"teams/teamA": None})
case("non-creator member deletes task", D, "member2A", "delete", "tasks/taskA")

case("ex-member anonymizes own task", A, "stranger", "update", "tasks/taskOld",
     dict(WORLD["tasks/taskOld"], createdBy="deleted_user"))
case("ex-member anonymizes assigned task", A, "stranger", "update", "tasks/taskOld",
     dict(WORLD["tasks/taskOld"], assignedTo="deleted_user"))
case("ex-member anonymizes own self-assigned task (one write)", A, "stranger",
     "update", "tasks/taskOld",
     dict(WORLD["tasks/taskOld"], createdBy="deleted_user", assignedTo="deleted_user"))
case("ex-member anonymizes someone else's assignment", D, "stranger", "update",
     "tasks/taskOld2",
     dict(WORLD["tasks/taskOld2"], createdBy="deleted_user", assignedTo="deleted_user"))
case("ex-member anonymizes only own createdBy", A, "stranger", "update",
     "tasks/taskOld2", dict(WORLD["tasks/taskOld2"], createdBy="deleted_user"))
case("ex-member reassigns old task to self", D, "memberB", "update", "tasks/taskOld",
     dict(WORLD["tasks/taskOld"], assignedTo="memberB"))
case("ex-member edits old task", D, "stranger", "update", "tasks/taskOld",
     dict(WORLD["tasks/taskOld"], title="changed"))
case("ex-member anonymizes + edits", D, "stranger", "update", "tasks/taskOld",
     dict(WORLD["tasks/taskOld"], createdBy="deleted_user", title="changed"))

# --- map snapshots ---
case("own map snapshot", A, "memberA", "update", "mapSnapshots/memberA", {"x": 1})
case("other's map snapshot", D, "memberA", "get", "mapSnapshots/memberB")


def run_on_rules_api():
    """Yields (passed, details) per case."""
    with open(RULES) as f:
        rules = f.read()
    body = {
        "source": {"files": [{"name": "firestore.rules", "content": rules}]},
        "testSuite": {"testCases": [tc for _, tc, _ in CASES]},
    }
    res = http("POST", f"https://firebaserules.googleapis.com/v1/projects/{PROJECT}:test",
               body, token())
    for issue in res.get("issues", []):
        print("ISSUE:", issue)
    results = res.get("testResults", [])
    if len(results) != len(CASES):
        sys.exit(f"Got {len(results)} results for {len(CASES)} cases")
    for result in results:
        details = result.get("debugMessages", [])[:3]
        if result.get("errorPosition"):
            details.append(f"at {result['errorPosition']}")
        yield result.get("state") == "SUCCESS", details


def http(method, url, body=None, bearer=None):
    headers = {"Content-Type": "application/json"}
    if bearer:
        headers["Authorization"] = f"Bearer {bearer}"
    data = None if body is None else json.dumps(body).encode()
    req = urllib.request.Request(url, method=method, data=data, headers=headers)
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


# ---------------- emulator ----------------
def firestore_value(v):
    if isinstance(v, bool):
        return {"booleanValue": v}
    if isinstance(v, int):
        return {"integerValue": str(v)}
    if isinstance(v, str):
        return {"stringValue": v}
    if isinstance(v, list):
        return {"arrayValue": {"values": [firestore_value(x) for x in v]}}
    raise TypeError(type(v))


def emulator_token(auth):
    """An unsigned token, which only the emulator accepts."""
    def part(d):
        return base64.urlsafe_b64encode(json.dumps(d).encode()).rstrip(b"=").decode()
    uid = auth["uid"]
    claims = {"sub": uid, "user_id": uid, "aud": PROJECT, "iat": 0,
              "iss": f"https://securetoken.google.com/{PROJECT}", **auth["token"]}
    return f"{part({'alg': 'none', 'type': 'JWT'})}.{part(claims)}."


def run_on_emulator():
    """Yields (passed, details) per case, each on a freshly seeded database."""
    host = "http://" + os.environ.get("FIRESTORE_EMULATOR_HOST", "127.0.0.1:8080")
    root = f"projects/{PROJECT}{DB}"

    def write(path, data):
        name = f"{root}/{path}"
        if data is None:
            return {"delete": name}
        return {"update": {"name": name,
                           "fields": {k: firestore_value(v) for k, v in data.items()}}}

    def commit(writes, bearer):
        http("POST", f"{host}/v1/{root}:commit", {"writes": writes}, bearer)

    for _, tc, extra in CASES:
        request = tc["request"]
        method, path = request["method"], request["path"][len(DB) + 1:]
        http("DELETE", f"{host}/emulator/v1/{root}")
        # A case about creating a document needs it to be absent.
        commit([write(p, d) for p, d in WORLD.items()
                if not (method == "create" and p == path)], "owner")
        # A get needs a document to find, or it is a 404 whatever the rules say.
        if path not in WORLD and method in ("get", "update"):
            commit([write(path, {"seeded": True})], "owner")
        bearer = emulator_token(request["auth"]) if request["auth"] else None
        try:
            if method == "get":
                http("GET", f"{host}/v1/{root}/{path}", bearer=bearer)
            elif method == "list":
                http("GET", f"{host}/v1/{root}/{path.split('/')[0]}", bearer=bearer)
            else:
                data = request["resource"]["data"] if method != "delete" else None
                commit([write(path, data), *(write(p, d) for p, d in extra.items())], bearer)
            allowed, details = True, []
        except urllib.error.HTTPError as e:
            details = [e.read().decode()[:300]]
            if e.code != 403:
                yield False, details
                continue
            allowed = False
        yield allowed == (tc["expectation"] == A), details


def main():
    failed = 0
    results = run_on_emulator() if EMULATOR else run_on_rules_api()
    for (name, tc, _), (passed, details) in zip(CASES, results):
        failed += not passed
        print(f"{'PASS' if passed else 'FAIL'}  [{tc['expectation']:5}] {name}")
        if not passed:
            for line in details:
                print("        ", line)
    print(f"\n{len(CASES) - failed}/{len(CASES)} passed")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
