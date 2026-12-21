# TypeScript sandbox

This image already has `ipso`, dependency-cruiser, ESLint, and Semgrep.

```bash
cd /work/typescript
bash e2e.sh
```

The compliant `services/` tree passes. The script then writes a copy that imports another service's `internal/` directory, calls `eval`, and leaves a floating Promise. Those three checks fail. Restore the original files, or start from a fresh container, to return to green.
