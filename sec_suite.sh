#!/bin/bash

LOG_DIR="$HOME/sec-suite/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/suite_$(date +%Y-%m-%d_%H-%M-%S).log"
ALERT_COUNT=0

log() {
    echo "$1" | tee -a "$LOG_FILE"
}

run_module() {
    local NAME="$1"
    local CMD="$2"

    log ""
    log ">>> [MODULE] $NAME"
    log "--------------------------------------------------"
    eval "$CMD" 2>&1 | tee -a "$LOG_FILE"
    local STATUS=${PIPESTATUS[0]}

    if [ "$STATUS" -ne 0 ]; then
        log "[!] $NAME returned alert/error status ($STATUS)"
        ALERT_COUNT=$((ALERT_COUNT + 1))
    fi
}

run_suid()    { run_module "SUID Privilege Auditor" "(cd \"$HOME/suid-auditor\" && ./suid_audit.sh audit)"; }
run_procs()   { run_module "Reverse Shell & Socket Hunter" "(cd \"$HOME/process-hunter\" && ./hunter.sh)"; }
run_fim()     { run_module "File Integrity Monitor (FIM)" "(cd \"$HOME/fim-guard\" && ./fim.sh check)"; }
run_auth()    { run_module "SSH Brute-Force Sentinel" "(cd \"$HOME/auth-sentinel\" && ./auth_sentinel.sh)"; }
run_recon()   { run_module "Local TCP Port & Banner Recon" "(cd \"$HOME/tcp-recon\" && ./tcp_recon.sh 127.0.0.1)"; }

run_all() {
    log "=================================================="
    log "       UNIFIED SECURITY OPERATIONS SUITE          "
    log "=================================================="
    log "Host: $(hostname) | User: $(whoami) | $(date)"

    run_suid
    run_procs
    run_fim
    run_auth
    run_recon

    log ""
    log "=================================================="
    if [ "$ALERT_COUNT" -eq 0 ]; then
        log "[+] SUITE VERDICT: ALL CLEAR (0 module alerts)"
    else
        log "[!] SUITE VERDICT: $ALERT_COUNT MODULE(S) FLAGGED ALERTS"
    fi
    log "[+] Unified log saved to: $LOG_FILE"
    log "=================================================="
}

case "$1" in
    --all)   run_all ;;
    --suid)  run_suid ;;
    --procs) run_procs ;;
    --fim)   run_fim ;;
    --auth)  run_auth ;;
    --recon) run_recon ;;
    "")
        while true; do
            echo ""
            echo "=== SEC-SUITE COMMAND CENTER ==="
            echo "1) Run Full Security Sweep (All 5 Modules)"
            echo "2) SUID Privilege Audit"
            echo "3) Reverse Shell Socket Hunt"
            echo "4) File Integrity Check (FIM)"
            echo "5) SSH Brute-Force Scan"
            echo "6) Local TCP Port & Banner Recon"
            echo "0) Exit"
            read -rp "Select an option [0-6]: " CHOICE
            case "$CHOICE" in
                1) run_all ;;
                2) run_suid ;;
                3) run_procs ;;
                4) run_fim ;;
                5) run_auth ;;
                6) run_recon ;;
                0) exit 0 ;;
                *) echo "[!] Invalid choice." ;;
            esac
        done
        ;;
    *)
        echo "Usage: $0 [--all|--suid|--procs|--fim|--auth|--recon]"
        exit 1
        ;;
esac

[ "$ALERT_COUNT" -eq 0 ] && exit 0 || exit 1
