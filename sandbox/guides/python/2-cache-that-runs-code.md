# A cache file that can take over the server

## Who's involved

- **Ravi**, backend developer. Makes a slow page faster.
- **Nadia**, security engineer.

## What happened

Ravi stores results in a cache file and reads them back with pickle. The page is ten times faster.

## How it usually goes wrong

pickle can run code while it loads a file. Anyone who can write to the cache folder can now run commands as the shop. Nobody asks about it, because the pull request is about speed.

## What ipso changes

The team decided not to load pickle data. ipso finds the call with Semgrep.

## See it happen

### Open the project

This makes a fresh copy of the project and prepares its rules.

```bash
cd "$(mktemp -d)"
cp -R /work/python/. .
ipso compile
```

### Ravi: write the cache

A small new file in the infrastructure package.

```bash exit=1
cat > shop/infra/cache.py <<'PY'
import pickle


def load(blob):
    return pickle.loads(blob)
PY
ipso check semgrep shop
```

```text
no-pickle: checks[0] (block): python.no-pickle shop/infra/cache.py:5
```

Stopped, with the file and the line.

### Ravi: use JSON

The results are plain numbers and text, so JSON is enough.

```bash
cat > shop/infra/cache.py <<'PY'
import json


def load(blob):
    return json.loads(blob)
PY
ipso check semgrep shop
```

```text
no-pickle: checks[0] (block): pass
```

The page still has its cache, and a cache file is only data again.

## What changed for the team

- **Ravi** keeps the faster page.
- **Nadia** doesn't need to be in every review about speed.

## What ipso doesn't do here

The rule covers pickle. Other formats can run code too, and each one needs its own decision.
