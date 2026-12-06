#!/usr/bin/env bash
# Smoke test for the TavernAI Docker image, used by .github/workflows/docker.yml.
# Can also be run locally against an image built from this repository.
# Starts the image with empty data folders, checks that the web UI answers, then
# loads a model on the CPU backend, which loads the bundled llama.cpp libraries
# and their dependencies (such as libgomp).
#
# Usage: smoke-test.sh IMAGE MODEL_FILE    (port: SMOKE_PORT, default 8800)
set -euo pipefail

image=$1
model=$2
port=${SMOKE_PORT:-8800}
name="tavernai-smoke-$$"
work=$(mktemp -d)
mkdir -p "$work/user_data" "$work/config" "$work/models"
cp "$model" "$work/models/test.gguf"

cleanup() { docker rm -f "$name" > /dev/null 2>&1 || true; rm -rf "$work"; }
trap cleanup EXIT
fail() { echo "::error::$1"; docker logs "$name" 2>&1 | tail -n 50 || true; exit 1; }

docker run -d --name "$name" --user "$(id -u):$(id -g)" -p "$port:8800" \
  -v "$work/user_data:/app/user_data" -v "$work/config:/config" \
  -v "$work/models:/app/models:ro" "$image" > /dev/null

base=http://127.0.0.1:$port
api=$base/api/v1
for _ in $(seq 1 60); do
  [ "$(curl -s -o /dev/null -w '%{http_code}' "$api/auth/status")" = 200 ] && break
  sleep 2
done
curl -sf -o /dev/null "$base/" || fail "The web UI did not answer within 2 minutes"
docker logs "$name" 2>&1 | grep -E 'AppVersion|Now listening' || true

# Log in to the default profile (no password on a fresh install) and load the model.
cookies="$work/cookies"
curl -sf -c "$cookies" -b "$cookies" -H 'Content-Type: application/json' \
  -d '{"userId":1}' "$api/auth/login" > /dev/null || fail "Login failed"
csrf=$(curl -sf -c "$cookies" -b "$cookies" "$api/auth/csrf" | jq -r .token)
curl -s -b "$cookies" -c "$cookies" -H "Origin: $base" -H "X-CSRF-Token: $csrf" \
  -H 'Content-Type: application/json' \
  -d '{"modelPath":"/app/models/test.gguf","gpuLayerCount":0,"contextSize":512,"backendType":"cpu"}' \
  "$api/local-llm-inference/load"
echo
[ "$(curl -s -b "$cookies" "$api/local-llm-inference/status" | jq -r .isLoaded)" = true ] \
  || fail "The test model did not load on the CPU backend"
echo "Smoke test passed: web UI answered and the test model loaded on the CPU backend."
