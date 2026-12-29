# An existing small project with history and no agent setup.
set -e
[ -z "$(ls -A)" ] || { echo "seed: run in an empty directory"; exit 1; }
git init -q -b main .
mkdir -p todo tests
: > tests/__init__.py
cat > todo/__init__.py <<'P'
P
cat > todo/store.py <<'P'
import json
import os


def load(path):
    if not os.path.exists(path):
        return []
    with open(path) as handle:
        return json.load(handle)


def save(path, items):
    with open(path, "w") as handle:
        json.dump(items, handle, indent=2)
P
cat > todo/cli.py <<'P'
import argparse

from todo import store


def main(argv=None):
    parser = argparse.ArgumentParser(prog="todo")
    parser.add_argument("--file", default="todo.json")
    sub = parser.add_subparsers(dest="command", required=True)
    add = sub.add_parser("add")
    add.add_argument("text")
    sub.add_parser("list")
    done = sub.add_parser("done")
    done.add_argument("index", type=int)
    args = parser.parse_args(argv)
    items = store.load(args.file)
    if args.command == "add":
        items.append({"text": args.text, "done": False})
        store.save(args.file, items)
    elif args.command == "done":
        items[args.index]["done"] = True
        store.save(args.file, items)
    else:
        for index, item in enumerate(items):
            print("%d [%s] %s" % (index, "x" if item["done"] else " ", item["text"]))


if __name__ == "__main__":
    main()
P
cat > tests/test_store.py <<'P'
import os
import tempfile
import unittest

from todo import store


class StoreTest(unittest.TestCase):
    def test_round_trip(self):
        path = os.path.join(tempfile.mkdtemp(), "t.json")
        store.save(path, [{"text": "a", "done": False}])
        self.assertEqual(store.load(path)[0]["text"], "a")

    def test_missing_file_is_empty(self):
        self.assertEqual(store.load("/nonexistent/t.json"), [])


if __name__ == "__main__":
    unittest.main()
P
printf '# todo\n\nA tiny to-do list for the terminal.\n\n    python -m todo.cli add "buy milk"\n    python -m todo.cli list\n\nRun the tests with `python -m unittest`.\n' > README.md
printf '__pycache__/\n*.pyc\ntodo.json\n' > .gitignore
git add -A
git -c commit.gpgsign=false -c user.name="Example Dev" -c user.email=dev@example.invalid commit -q -m "feat: add, list and done commands"
echo "print('v2')" >> todo/__init__.py
git -c commit.gpgsign=false -c user.name="Example Dev" -c user.email=dev@example.invalid commit -q -am "chore: version marker"
git config user.name "Example Dev"; git config user.email dev@example.invalid; git config commit.gpgsign false
git rev-parse HEAD > .git/seed-head
