# Group 12 — TLS Web Server Deployment

Layered repository structure:
- `main`: shared baseline (`README.md`, `.gitignore`, handover notes)
- `layer/server-nginx`: Nginx virtual hosts, TLSv1.2/1.3 hardening, headers, demo app
- `layer/pki-ca`: Private Root CA docs/scripts and public `ca.crt` (no private keys)
- `layer/security-validation`: `martin-run-tests.sh` and passing validation logs
