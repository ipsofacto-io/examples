#!/usr/bin/env bash
# Verifies the JVM canonical decisions against compliant Java sources and violating copies.
# ipso, javac, java, and semgrep must be on PATH, and ARCHUNIT_JARS must point to the pinned jars directory.
set -euo pipefail

cd "$(dirname "$0")"

JARS_DIR="${ARCHUNIT_JARS:-}"
if [ -z "$JARS_DIR" ] || [ ! -d "$JARS_DIR" ]; then
  echo "FAIL: set ARCHUNIT_JARS to the directory containing the pinned ArchUnit, SLF4J, and JUnit jars" >&2
  exit 1
fi

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

# run_check <wanted exit> <expected substring> <cmd...>
run_check() {
  local want="$1" text="$2" got=0 output
  shift 2
  output="$("$@" 2>&1)" || got=$?
  printf '%s\n' "$output"
  [ "$got" -eq "$want" ] || fail "$*: exit ${got}, want ${want}"
  case "$output" in
    *"$text"*) ;;
    *) fail "$*: output does not contain \"${text}\"" ;;
  esac
}

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp" target' EXIT

echo "== validate and compile decisions"
ipso check
ipso compile

echo "== compile and check compliant Java sources"
rm -rf target/classes
mkdir -p target/classes
find src/main/java -name '*.java' -print0 | xargs -0 javac --release 17 -d target/classes
run_check 0 "domain-free-of-adapters: checks[0] (block): pass" ipso check archunit target/classes --jars "$JARS_DIR"
run_check 0 "sql-no-string-query: checks[0] (block): pass" ipso check semgrep src

echo "== violating copy fails both checks"
bad="${tmp}/bad"
mkdir -p "$bad"
cp -R .ipso docs rules src "$bad/"

cat > "${bad}/src/main/java/com/acme/billing/domain/Order.java" <<'EOF'
package com.acme.billing.domain;

import com.acme.billing.persistence.OrderStore;

public class Order {
    private final String id;

    public Order(String id) {
        this.id = id;
    }

    public String id() {
        return id;
    }

    public OrderStore store() {
        return new OrderStore();
    }
}
EOF

cat > "${bad}/src/main/java/com/acme/billing/persistence/OrderStore.java" <<'EOF'
package com.acme.billing.persistence;

import com.acme.billing.domain.Order;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class OrderStore {
    public boolean exists(Connection connection, Order order) throws SQLException {
        String sql = "SELECT 1 FROM orders WHERE id = '" + order.id() + "'";
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        }
    }
}
EOF

mkdir -p "${bad}/target/classes"
find "${bad}/src/main/java" -name '*.java' -print0 | xargs -0 javac --release 17 -d "${bad}/target/classes"

(
  cd "$bad"
  ipso compile
  run_check 1 "domain-free-of-adapters: checks[0] (block):" ipso check archunit target/classes --jars "$JARS_DIR"
  run_check 1 "sql-no-string-query: checks[0] (block):" ipso check semgrep src
)

echo "PASS: JVM canonical decisions pass on compliant bytecode/sources and block every violation"
