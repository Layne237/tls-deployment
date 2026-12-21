#!/usr/bin/env bash
# Group 12 - TLS + Web Server Deployment
# MARTIN: security tests of the HTTPS server
# Works on Ubuntu, WSL or Git Bash (Windows). Run AFTER Sanogo has enabled HTTPS.
#   bash martin-run-tests.sh                 (uses ./ca.crt if present)
#   bash martin-run-tests.sh path/to/ca.crt
# Results are saved in test-results-<date>.txt

SITE="group12.local"
CA="${1:-ca.crt}"
LOG="test-results-$(date +%Y%m%d-%H%M).txt"
PASS=0; FAIL=0

if [ -f "$CA" ]; then CURL_CA=(--cacert "$CA"); OSSL_CA=(-CAfile "$CA"); CA_INFO="$CA";
else CURL_CA=(); OSSL_CA=(); CA_INFO="system trust store"; fi

exec > >(tee "$LOG") 2>&1

ok()  { echo "  [PASS] $1"; PASS=$((PASS+1)); }
bad() { echo "  [FAIL] $1"; FAIL=$((FAIL+1)); }

tls_try() { # $1 = openssl option, extra args after
  echo | timeout 10 openssl s_client -connect "$SITE:443" -servername "$SITE" "${OSSL_CA[@]}" "$@" 2>&1
}

echo "=================================================="
echo " Group 12 - TLS tests on $SITE"
echo " Date: $(date)    CA used: $CA_INFO"
echo "=================================================="

echo; echo "1. HTTP -> HTTPS redirect"
CODE=$(curl -s -o /dev/null -w '%{http_code}' "http://$SITE/")
LOC=$(curl -sI "http://$SITE/" | grep -i '^location:' | tr -d '\r')
echo "  http://$SITE -> $CODE  $LOC"
if [ "$CODE" = "301" ] && echo "$LOC" | grep -qi "https://"; then ok "Redirect 301 to HTTPS"; else bad "No 301 redirect to HTTPS"; fi

echo; echo "2. HTTPS page with a trusted certificate"
CODE=$(curl -s "${CURL_CA[@]}" -o /dev/null -w '%{http_code}' "https://$SITE/")
echo "  https://$SITE -> $CODE"
if [ "$CODE" = "200" ]; then ok "HTTPS works, certificate accepted"; else bad "HTTPS failed (code $CODE) - check the certificate / CA"; fi

echo; echo "3. Certificate details"
CERT=$(tls_try | openssl x509 -noout -subject -issuer -dates 2>/dev/null)
echo "$CERT" | sed 's/^/  /'
if tls_try | grep -q "Verify return code: 0 (ok)"; then ok "Certificate chain verified"; else bad "Certificate chain NOT verified"; fi

echo; echo "4. TLS versions"
OUT=$(tls_try -tls1_3)
if echo "$OUT" | grep -q "TLSv1.3"; then ok "TLS 1.3 accepted"; else bad "TLS 1.3 not accepted"; fi
OUT=$(tls_try -tls1_2)
if echo "$OUT" | grep -q "TLSv1.2"; then ok "TLS 1.2 accepted"; else bad "TLS 1.2 not accepted"; fi
# SECLEVEL=0 lets OUR client offer old versions, so a refusal really comes from the server
for PAIR in "tls1_1:TLS 1.1" "tls1:TLS 1.0"; do
  V="${PAIR%%:*}"; L="${PAIR#*:}"
  OUT=$(tls_try -$V -cipher 'DEFAULT@SECLEVEL=0')
  if echo "$OUT" | grep -q "Protocol *: *TLSv1\(\.1\)\?$" && ! echo "$OUT" | grep -q "Cipher is (NONE)"; then
    bad "$L accepted (should be refused)"
  else
    ok "$L refused by server"
  fi
done

echo; echo "5. Security headers"
HDR=$(curl -sI "${CURL_CA[@]}" "https://$SITE/" | tr -d '\r')
echo "$HDR" | grep -i "strict-transport-security\|x-content-type-options\|x-frame-options\|^server:" | sed 's/^/  /'
echo "$HDR" | grep -qi "strict-transport-security" && ok "HSTS present" || bad "HSTS missing"
echo "$HDR" | grep -qi "x-content-type-options: nosniff" && ok "X-Content-Type-Options present" || bad "X-Content-Type-Options missing"
echo "$HDR" | grep -qi "x-frame-options" && ok "X-Frame-Options present" || bad "X-Frame-Options missing"
if echo "$HDR" | grep -i "^server:" | grep -q "[0-9]"; then bad "Server version visible (set server_tokens off)"; else ok "Server version hidden"; fi

echo; echo "6. Optional scanners"
if command -v nmap >/dev/null; then
  echo "  nmap ssl-enum-ciphers:"
  nmap --script ssl-enum-ciphers -p 443 "$SITE" | sed 's/^/    /'
else echo "  nmap not installed (skip). Install: sudo apt install nmap"; fi
if [ -x ./testssl.sh/testssl.sh ]; then
  echo "  testssl.sh running (takes 1-3 min)..."
  ./testssl.sh/testssl.sh --quiet --color 0 "https://$SITE" | sed 's/^/    /'
else echo "  testssl.sh not found (skip). Get it: git clone --depth 1 https://github.com/testssl/testssl.sh"; fi

echo
echo "=================================================="
echo " SUMMARY: $PASS passed, $FAIL failed"
echo " Full log saved in: $LOG"
echo "=================================================="
