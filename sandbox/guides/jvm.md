# JVM sandbox

This image already has `ipso`, JDK 21, the pinned ArchUnit jars, and Semgrep. `ARCHUNIT_JARS` points at `/opt/archunit-jars`.

```bash
cd /work/jvm
bash e2e.sh
```

The compliant billing service passes. The script then writes a domain class that depends on persistence and a SQL string concatenation. Both checks fail. A fresh container restores the sample.
