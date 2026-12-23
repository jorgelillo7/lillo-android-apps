"""A table on the live page with friends already sitting, for the store screenshots.

Each command is one step of the evening, done by the friends from outside the phone:

  open   opens the table with four friends and prints its link (one of the page's 30 new tables a day)
  call   one of them calls a round
  order  the four order
  pay    one of them pays the round

The table and who is who are kept in --state between commands.

Usage: python3 apps/penultima/tools/demo_table.py --state <file> open|call|order|pay
"""
import argparse
import json
import urllib.request
import uuid
from pathlib import Path

SITE = "https://penultima.jorgelillo.workers.dev"
FRIENDS = ["Javi", "Marta", "Dani", "Lucía"]
ORDERS = {"Javi": {"d": "doble"}, "Marta": {"d": "vino", "t": "Vino tinto"}, "Dani": {"d": "cana"}, "Lucía": {"d": "vermu"}}
PAYER, CENTS = "Marta", 1450


def post(path, body, cookie=None):
    """POSTs as the page does and returns the answer and the browser's cookie."""
    headers = {"Origin": SITE, "Content-Type": "application/json", "User-Agent": "penultima-store-captures"}
    if cookie:
        headers["Cookie"] = cookie
    request = urllib.request.Request(SITE + path, json.dumps(body).encode(), headers)
    with urllib.request.urlopen(request, timeout=20) as answer:
        given = answer.headers.get("Set-Cookie")
        return json.load(answer), (given.split(";")[0] if given else cookie)


def act(state, name, kind, **more):
    table, _ = post(f"/api/m/{state['token']}/act", {"id": str(uuid.uuid4()), "type": kind, **more}, state["cookies"][name])
    return table


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--state", type=Path, required=True)
    parser.add_argument("step", choices=["open", "call", "order", "pay"])
    args = parser.parse_args()

    if args.step == "open":
        table, cookie = post("/api/m", {"name": FRIENDS[0]})
        state = {"token": table["token"], "cookies": {FRIENDS[0]: cookie}}
        for name in FRIENDS[1:]:
            table, state["cookies"][name] = post(f"/api/m/{state['token']}/join", {"name": name})
        state["people"] = {person["name"]: person["id"] for person in table["people"]}
        args.state.write_text(json.dumps(state))
        print(f"{SITE}/m/{state['token']}")
        return

    state = json.loads(args.state.read_text())
    if args.step == "call":
        act(state, FRIENDS[0], "call", after=0)
    elif args.step == "order":
        for name, drink in ORDERS.items():
            act(state, name, "pick", round=1, person=state["people"][name], **drink)
    else:
        act(state, PAYER, "pay", round=1, payer=state["people"][PAYER], cents=CENTS)


if __name__ == "__main__":
    main()
