#!/usr/bin/env bash
# ============================================================================
# 2-allin-linubu.sh — SATU BARIS: jalankan 2a + 2b + 2c + 2e
# ============================================================================
# Untuk mesin Ubuntu/Debian yang SUDAH terinstall Hermes (tahap 2).
#
# MODE DEFAULT — SSH & Tailscale TIDAK disentuh, hostname TIDAK diubah:
#   curl -fsSL https://raw.githubusercontent.com/tommysllee/hermes-custom-ala-frosty-klunie/main/prompt-2-steps/2-allin-linubu.sh -o /tmp/2allin.sh && bash /tmp/2allin.sh
#
# MODE LENGKAP — ikut set SSH + VNC + Tailscale (hostname 5 segmen):
#   curl -fsSL .../2-allin-linubu.sh -o /tmp/2allin.sh && SETEL_SSH_TAILSCALE=1 NAMA="Ayam Goreng" PANGGILAN=Kogun TEMPAT=Keputih bash /tmp/2allin.sh
#
# Interaksi: hanya password sudo (sekali, di awal).
#
# Opsi:
#   LEWATI=2a,2c              lewati tahap tertentu (2a..2e, atau 2f utk gateway Telegram)
#   SETEL_SSH_TAILSCALE=1     paksa ikut setel SSH + Tailscale (2d)
#   TANPA_DOCKER=1            lewati stack docker (dioper ke 2a)
#
# Tahap akhir (2f) memandu setting gateway Telegram (BotFather -> token ->
# allowed user -> restart -> uji kirim pesan). Ini WAJIB beres sebelum
# langkah 3 (3-switch-focused-deepseek.md) karena langkah 3 memasang
# plugin clearance yang bergantung pada gateway Telegram.
# ============================================================================
set -uo pipefail

PUB_RAW="https://raw.githubusercontent.com/tommysllee/hermes-custom-ala-frosty-klunie/main/prompt-2-steps"

# DEFAULT: SSH & Tailscale dilewati (dianggap sudah beres).
# Mode default hanya menyisakan timezone WIB + VNC dari tahap 2d.
if [ -z "${LEWATI+x}" ]; then LEWATI=""; fi
SETEL_SSH_TAILSCALE="${SETEL_SSH_TAILSCALE:-0}"
if [ "$SETEL_SSH_TAILSCALE" = "1" ]; then
  unset LEWATI_SSH LEWATI_TAILSCALE
else
  export LEWATI_SSH=1 LEWATI_TAILSCALE=1
fi

LOG="$HOME/.hermes/logs/2-allin.log"
mkdir -p "$(dirname "$LOG")" 2>/dev/null

ok()   { printf '  ✓ %s\n' "$*"; }
warn() { printf '  ! %s\n' "$*"; }
fail() { printf '  ✗ %s\n' "$*"; }
banner() { printf '\n══════ %s ══════\n' "$*"; }

# ---- pra-syarat -----------------------------------------------------------
if ! command -v hermes >/dev/null 2>&1; then
  fail "hermes tidak ditemukan di PATH. Jalankan script ini SETELAH Hermes terinstall."
  exit 1
fi
if ! command -v curl >/dev/null 2>&1; then
  fail "curl tidak ada. Pasang dulu: sudo apt-get install -y curl"
  exit 1
fi

# ---- sudo di awal (sekali) supaya tidak diminta berulang ------------------
if [ "$(id -u)" != "0" ]; then
  if command -v sudo >/dev/null 2>&1; then
    echo "Script ini butuh sudo — masukkan password SEKALI di awal."
    sudo -v || { fail "sudo gagal"; exit 1; }
    ( while true; do sudo -n true 2>/dev/null || exit; sleep 50; done ) &
    SUDO_KEEPALIVE=$!
    trap 'kill "$SUDO_KEEPALIVE" 2>/dev/null || true' EXIT
  fi
fi

skipped() {
  case ",${LEWATI:-}," in *",$1,"*) return 0 ;; *) return 1 ;; esac
}

FAILED=""
run_stage() {
  local id="$1" file="$2" label="$3"
  shift 3
  if skipped "$id"; then
    warn "$label — dilewati"
    return 0
  fi
  banner "$label"
  local tmp="/tmp/_2stage_$id.sh"
  if ! curl -fsSL "$PUB_RAW/$file" -o "$tmp"; then
    fail "gagal unduh $file"
    FAILED="$FAILED $label"
    return 0
  fi
  if bash "$tmp" "$@"; then
    ok "$label selesai"
  else
    warn "$label selesai dengan error (lihat log di ~/.hermes/logs/)"
    FAILED="$FAILED $label"
  fi
}

echo "══ TAHAP 2 — ALAT + AUTOSTART + MAINTENANCE + VNC + TOKEN ══"
echo "  log: $LOG"
if [ "$SETEL_SSH_TAILSCALE" = "1" ]; then
  echo "  SSH & Tailscale : IKUT disetel (mode lengkap)"
else
  echo "  SSH & Tailscale : tidak disentuh (sudah dipasang di langkah 1)"
  echo "  hostname server : tidak disentuh (sudah diset saat instalasi Ubuntu)"
fi

run_stage 2a 2a-tools-linubu.sh        "2a — alat dasar + stack docker + camofox + STT + routing web"
run_stage 2b 2b-autostart-linubu.sh    "2b — autostart system-level + linger"
run_stage 2c 2c-maintenance-linubu.sh  "2c — autoclean harian + autoupdate apt + restart gateway"
run_stage 2d 2d-remote-linubu.sh       "2d — timezone WIB + VNC (SSH/Tailscale dilewati)"
run_stage 2e 2e-token-monitor.sh       "2e — monitor token tiap 6 jam"

# ---- 2f: GATEWAY TELEGRAM (panduan langsung) ------------------------------
# Langkah 3 (plugin clearance) butuh gateway Telegram sudah tersambung dulu.
# Bagian ini memandu sampai bot Telegram benar-benar bisa dipakai.
ENVF="$HOME/.hermes/.env"
baca_env() { grep -E "^$1=" "$ENVF" 2>/dev/null | tail -1 | cut -d= -f2- | tr -d '"'"'" | tr -d '\r'; }
tulis_env() {
  local k="$1" v="$2" tmp
  [ -f "$ENVF" ] || : > "$ENVF"
  chmod 600 "$ENVF" 2>/dev/null || true
  tmp="$(mktemp)"
  grep -v -E "^${k}=" "$ENVF" > "$tmp" 2>/dev/null || true
  printf '%s=%s\n' "$k" "$v" >> "$tmp"
  cat "$tmp" > "$ENVF"
  rm -f "$tmp"
}

if skipped 2f; then
  warn "2f — gateway Telegram dilewati (LEWATI=2f)"
else
  banner "2f — GATEWAY TELEGRAM (wajib untuk langkah 3: plugin clearance)"
  TGTOK="$(baca_env TELEGRAM_BOT_TOKEN)"
  TGOWN="$(baca_env TELEGRAM_ALLOWED_USERS)"
  if [ -n "$TGTOK" ] && [ -n "$TGOWN" ]; then
    ok "gateway Telegram sudah terkonfigurasi (token + allowed user ada)"
  elif [ ! -t 0 ]; then
    warn "bukan terminal interaktif — 2f dilewati. Jalankan manual:"
    echo "     1) Telegram -> @BotFather -> /newbot -> salin token"
    echo "     2) tambahkan ke $ENVF : TELEGRAM_BOT_TOKEN=<token> dan TELEGRAM_ALLOWED_USERS=<id angka>"
    echo "     3) sudo systemctl restart hermes-gateway.service"
  else
    if [ -z "$TGTOK" ]; then
      echo
      echo "  ── 1/4 Buat bot di Telegram (sekali saja)"
      echo "     a. Buka Telegram -> cari @BotFather -> tekan START"
      echo "     b. Ketik: /newbot"
      echo "     c. Beri nama bot (bebas), lalu username (wajib berakhiran _bot)"
      echo "     d. BotFather mengirim token seperti 123456789:AAH...  -> salin SEMUA"
      while :; do
        read -r -p "     Tempel token BotFather: " T
        T="$(printf '%s' "$T" | tr -d '[:space:]')"
        if [[ "$T" =~ ^[0-9]{6,15}:[A-Za-z0-9_-]{30,}$ ]]; then TGTOK="$T"; break; fi
        warn "format token tidak cocok (harus angka:angka-huruf panjang). Coba lagi atau Ctrl+C"
      done
      tulis_env TELEGRAM_BOT_TOKEN "$TGTOK"
      ok "token disimpan di $ENVF (mode 600)"
    fi

    echo
    echo "  ── 2/4 Cek token ke Telegram (getMe)"
    BOTUSER=""
    ME="$(curl -fsS -m 20 "https://api.telegram.org/bot${TGTOK}/getMe" 2>/dev/null || true)"
    BOTUSER="$(printf '%s' "$ME" | sed -n 's/.*"username":"\([^"]*\)".*/\1/p')"
    if printf '%s' "$ME" | grep -q '"ok":true'; then
      ok "token sah — bot: @${BOTUSER:-?}"
    else
      warn "getMe gagal — token mungkin salah / belum aktif; lanjut saja lalu periksa"
    fi

    if [ -z "$TGOWN" ]; then
      echo
      echo "  ── 3/4 Siapa yang boleh memerintah bot"
      echo "     Telegram ID Anda = satu-satunya orang yang diizinkan bicara dengan bot ini."
      echo "     Cara cek: kirim pesan apa saja ke @userinfobot -> lihat angka 'Id'."
      while :; do
        read -r -p "     Telegram user ID Anda: " ID
        ID="$(printf '%s' "$ID" | tr -d '[:space:]')"
        if [[ "$ID" =~ ^[0-9]{5,15}$ ]]; then break; fi
        warn "harus angka (5-15 digit)"
      done
      tulis_env TELEGRAM_ALLOWED_USERS "$ID"
      [ -z "$(baca_env TELEGRAM_HOME_CHANNEL)" ] && tulis_env TELEGRAM_HOME_CHANNEL "$ID"
      ok "hanya ID $ID yang diizinkan"
    fi

    echo
    echo "  ── 4/4 Jalankan + cek gateway"
    # gateway system-level (2b sudah pasang unit system + mask unit user).
    # JANGAN pakai 'hermes gateway install' tanpa --system: itu bikin unit user duplikat.
    if [ -f /etc/systemd/system/hermes-gateway.service ]; then
      sudo systemctl restart hermes-gateway.service 2>/dev/null || warn "restart gateway (system) gagal"
    elif systemctl --user is-active --quiet hermes-gateway.service 2>/dev/null; then
      systemctl --user restart hermes-gateway.service 2>/dev/null || warn "restart gateway (user) gagal"
    else
      sudo hermes gateway install --system --start-now >/dev/null 2>&1 || \
        warn "gateway belum terpasang — jalankan: sudo hermes gateway install --system --start-now"
    fi
    sleep 4
    if systemctl is-active --quiet hermes-gateway.service 2>/dev/null; then
      ok "hermes-gateway.service AKTIF (system)"
    elif systemctl --user is-active --quiet hermes-gateway.service 2>/dev/null; then
      ok "hermes-gateway.service AKTIF (user)"
    else
      warn "hermes-gateway.service BELUM aktif — cek: hermes gateway status ; journalctl -u hermes-gateway -n 30"
    fi

    echo
    echo "  ── UJI: buka Telegram, cari bot @${BOTUSER:-<username bot>} dan kirim: halo"
    read -r -p "     Sudah dibalas bot? (y/N): " J
    case "${J:-n}" in
      y|Y|ya|YA) ok "gateway Telegram tersambung — lanjut ke langkah 3 (plugin clearance)" ;;
      *) warn "kalau belum dibalas: pastikan TELEGRAM_ALLOWED_USERS benar, lalu: hermes gateway status" ;;
    esac
  fi
fi

# ---- ringkasan ------------------------------------------------------------
banner "RINGKASAN AKHIR"
printf '  timezone    : %s\n' "$(timedatectl show -p Timezone --value 2>/dev/null || echo '?')"
printf '  gateway     : %s / %s\n' \
  "$(systemctl is-enabled hermes-gateway.service 2>/dev/null || echo '?')" \
  "$(systemctl is-active hermes-gateway.service 2>/dev/null || echo '?')"
printf '  linger      : %s\n' "$(loginctl show-user "${USER:-$(id -un)}" -p Linger --value 2>/dev/null || echo '?')"
printf '  ssh         : %s (tidak diubah script ini)\n' "$(systemctl is-active ssh 2>/dev/null || systemctl is-active sshd 2>/dev/null || echo '?')"
if command -v tailscale >/dev/null 2>&1; then
  printf '  tailscale   : %s\n' "$(tailscale ip -4 2>/dev/null | head -1 || echo 'no-ip')"
fi
printf '  docker      : %s\n' "$(command -v docker >/dev/null 2>&1 && docker ps --format '{{.Names}}' 2>/dev/null | tr '\n' ' ' || echo 'tidak ada')"
printf '  cron        : %s entri maintenance\n' "$(crontab -l 2>/dev/null | grep -c daily_clean || echo 0)"
printf '  token cron  : %s job\n' "$(hermes cron list 2>/dev/null | grep -ci 'token')"
printf '  telegram    : token %s · allowed  %s\n' \
  "$([ -n "$(baca_env TELEGRAM_BOT_TOKEN)" ] && echo 'ADA' || echo 'BELUM')" \
  "$(baca_env TELEGRAM_ALLOWED_USERS || true)"
printf '  remote view : bash ~/.hermes/remote-view/remote-view.sh start\n'

if [ -n "$FAILED" ]; then
  echo
  warn "TAHAP DENGAN ERROR:$FAILED"
  echo "  Cek log: ls -t ~/.hermes/logs/*.log | head"
  exit 1
fi

echo
ok "SEMUA TAHAP YANG DIPILIH SELESAI TANPA ERROR"
exit 0
