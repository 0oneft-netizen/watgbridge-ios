#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
TASK_DISCONNECT_TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TASK_DISCONNECT_TEST_DIR"' EXIT
swiftc -swift-version 5 -parse-as-library \
  WhatsAppBridge/Services/AccountDisconnectPolicy.swift \
  Tests/AccountDisconnectPolicyTests.swift \
  -o "$TASK_DISCONNECT_TEST_DIR/disconnect-notification-tests"
"$TASK_DISCONNECT_TEST_DIR/disconnect-notification-tests"
