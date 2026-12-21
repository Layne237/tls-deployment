# Group 12 — TLS + Web Server Deployment (`group12.local`)

**Institution:** Institut Universitaire de la Côte (IUC), Douala — School of Engineering and Applied Sciences  
**Domain:** `group12.local` (Lab Server IP: `192.168.29.81`)  
**Security Baseline:** Nginx hardened with HTTP→HTTPS `301` redirect, TLSv1.2 / TLSv1.3 only, HSTS, security headers, private `Group12 Root CA`, and automated `11/11` verification suite.

---

## Repository Structure & Branching Model

This repository uses a **layer-per-branch** workflow so every team member owns a dedicated directory and branch without merge conflicts:

* `main` — Shared baseline (`README.md`, `.gitignore`, architecture overview, handover notes).
* `layer/server-nginx` — Server & Nginx hardening layer (`nginx/`).
* `layer/pki-ca` — Private PKI & Certificate Authority layer (`pki/`).
* `layer/security-validation` — Security testing, Wireshark verification & automated logs (`validation/`).

```text
tls-deployment/
├── .gitignore
├── README.md
├── docs/          # Shared architecture notes, report PDF links, handover checklist
├── nginx/         # Sanogo Yaya — server configs, TLS hardening, demo login page
├── pki/           # Minga Itoumbou Wilfried Terrance — CA scripts, SAN docs, public ca.crt
└── validation/    # Song Martin Ariel Eudes — automated test script & passing logs
