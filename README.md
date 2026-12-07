# Unified CLI Security Operations Suite (`sec-suite`)

A modular Bash security orchestrator that unifies SUID privilege auditing, live reverse-shell socket hunting, SHA-256 file integrity monitoring, SSH brute-force detection, and pure-Bash TCP port reconnaissance behind a single interactive menu and non-interactive CLI entrypoint.

## Architecture & Modules
- **SUID Privilege Auditor (`suid-auditor`):** Audits SUID binaries against a trusted baseline (`find -perm -4000`).
- **Reverse Shell & Socket Hunter (`process-hunter`):** Detects shells and scripting engines holding active network sockets (`ss -tunap`).
- **File Integrity Monitor (`fim-guard`):** Verifies SHA-256 cryptographic baselines on critical `/etc/` files (`sha256sum -c`).
- **SSH Brute-Force Sentinel (`auth-sentinel`):** Parses `systemd` `sshd` logs via `journalctl` and `awk` to alert on repeated login failures.
- **TCP Port & Banner Recon (`tcp-recon`):** Probes open TCP ports and grabs service banners using native Bash `/dev/tcp` sockets.

## Concepts Practiced
- **Subshell Isolation (`(cd ... && ./script.sh)`):** Executing independent modules in isolated directory contexts without altering the parent shell's working directory.
- **Pipeline Exit-Code Aggregation (`${PIPESTATUS[0]}`):** Capturing each module's true exit status through `tee` logging to compute a unified suite verdict (`0` = clean, `1` = alert).
- **Dual CLI Modes:** Supporting both automated `--all` / per-module flags for scheduled sweeps and an interactive `while` + `case` terminal menu.

## Usage

Make the orchestrator executable:
```bash
chmod +x sec_suite.sh

