# Python sandbox

This image already has `ipso`, a `python` with import-linter 2.15 and grimp 3.18, and Semgrep 1.182.1.

```bash
cd /work/python
bash e2e.sh
```

The shop packages pass. The script then writes a copy where `shop.domain` imports `shop.infra` and a module calls `pickle.loads`. Both checks fail. A fresh container restores the sample.
