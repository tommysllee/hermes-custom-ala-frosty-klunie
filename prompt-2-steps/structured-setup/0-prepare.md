# LANGKAH 0 — PERSIAPAN SEBELUM APA PUN

> **Terakhir update:** Senin, 21 Desember 2026 · 16:50 WIB
> **Siapa yang mengerjakan:** orang yang memasang (bukan AI). Ini semua di luar sistem.
> **Jangan lewati satu pun.** Kalau langkah 0 belum beres, langkah 1 & 2 akan gagal
> dengan error yang membingungkan.

---

## Kenapa langkah ini ada

Script `1-*` dan `2-*` menganggap mesin **baru, bersih, dan tersambung internet**.
Kalau salah satu dari empat hal di bawah belum siap, script tetap jalan tapi
berhenti di tengah — dan sisa pekerjaannya harus diulang manual.

Empat hal itu: **email khusus**, **Ubuntu Server terpasang**, **Hermes blank slate
terpasang**, dan **perangkat fisik tersedia**.

---

## A. Buat Gmail khusus + akun pendukung (15 menit)

**Jangan pakai email pribadi bos.** Akun Google ini akan dipegang AI agent untuk
Drive, Sheets, dan backup. Kalau tercampur email pribadi, riwayat dan berkas jadi
kacau dan susah dipisah.

### A.1 Format email — pakai pola ini, jangan dikarang sendiri

```
Pola  : cli.<nama>.<nick>.<lokasi>@gmail.com
       cli    = penanda akun ini dipakai untuk CLI/agent
       nama   = nama depan klien, huruf kecil
       nick   = panggilan singkat klien (boleh nama belakang)
       lokasi = kota/kabupaten klien, huruf kecil tanpa spasi

Contoh: cli.gunawan.gun.surabaya@gmail.com
        cli.yanuar.yan.sidoarjo@gmail.com
        cli.siti.siti.jaksel@gmail.com
```

**Semua akun lain didaftarkan dengan tombol "Continue with Google" memakai
Gmail ini** — bukan daftar email+password terpisah. Satu Gmail, satu pemilik,
satu tempat 2FA.

Yang perlu dicatat saat mendaftar:

```
  - nomor HP untuk verifikasi (boleh nomor bos atau nomor pemasang)
  - tanggal lahir  (jangan asal — dipakai kalau akun perlu dipulihkan)
  - password       → simpan di tempat aman, BUKAN di repo
```

**Setelah jadi, langsung aktifkan 2FA** dan simpan kode cadangannya. Akun ini
memegang backup seluruh sistem; kalau hilang, backup ikut hilang.

### A.2 Akun lain yang wajib dibuat di hari yang sama — urutan ini, SEMUA lewat "Continue with Google"

Bikin semuanya sekarang, jangan dicicil. Kalau satu belum ada, langkah 3 akan
berhenti di tengah. Pakai **Gmail di A.1** untuk semua tombol "Continue with
Google".

```
[ ] 1. Gmail        → pola cli.<nama>.<nick>.<lokasi>@gmail.com  (bagian A.1)
                      + 2FA aktif + kode cadangan disimpan

[ ] 2. Groq         → console.groq.com → Continue with Google → API key untuk STT
                      (Whisper large-v3, bahasa "id")

[ ] 3. OpenRouter   → openrouter.ai → Continue with Google → API key

[ ] 4. Cloudflare   → dash.cloudflare.com → Continue with Google
                      + Account ID + Account API Token (izin dicentang, lihat A.2.1)

[ ] 5. GitHub       → github.com → Continue with Google
                      + repo PRIVATE bernama "Pull Issue Content"
                      (nama ini yang dipakai script; jangan diganti)

[ ] 6. Project di Focused-Deepseek
                      → DeepSeek, tapi ikut ekosistem ini: FOKUS KERUCUT BISNIS,
                        tidak melebar. Jatah: 25% dari budget model.

[ ] 7. Workspace di Claude-Proof
                      → Claude, tapi ikut ekosistem ini: sudah DIPERCEPAT
                        (Fast Mode) dan DIUNBLOAT. Jatah: 75% dari budget model.
```

> **Jatah budget model (keras):** **Focused-Deepseek = 25%** ·
> **Claude-Proof = 75%**. Keduanya dibuat sekarang supaya siap; yang dipasang
> di langkah 3. Langkah 0 cukup Hermes jalan dengan OpenRouter DeepSeek.

**Focused-Deepseek — apa ini**

```
project     : project/API key DeepSeek khusus (bukan akun pribadi)
sifat       : DeepSeek yang ikut ekosistem ini — fokus kerucut bisnis, tidak melebar
jatah       : 25% dari budget model
dipakai     : TIDAK di langkah 0. Disiapkan sekarang supaya di langkah 3 tinggal dipilih.
```

**Claude-Proof — apa ini**

```
workspace   : workspace/API key Anthropic (platform.claude.com, Continue with Google)
sifat       : Claude yang ikut ekosistem ini — sudah DIPERCEPAT (Fast Mode aktif
              di akun) dan DIUNBLOAT
jatah       : 75% dari budget model
dipakai     : TIDAK di langkah 0. Disiapkan sekarang supaya di langkah 3 tinggal dipilih.
cache       : untuk model Anthropic, prompt caching WAJIB aktif dan TTL-nya 1 jam
              (lihat 3-switch poin 4.b) — tanpa itu biaya percakapan panjang
              membengkak dan Fast Mode tidak terasa.
```

Kenapa dibuat sekarang dan bukan nanti:

```
- Verifikasi akun (email, kartu, Fast Mode) tidak selalu langsung disetujui;
  menunggu di tengah langkah 3 membuat sesi terhenti.
- Kunci API dipakai di langkah 3 untuk mengaktifkan cache hit.
  Kalau belum ada, installer akan memakai model lain dan aturan cache
  tidak bisa diverifikasi.
- Satu hari pembuatan akun = satu catatan kredensial, lebih mudah diaudit
  dan dihapus kalau klien berhenti.
```


### A.2.1 Cloudflare — akun + Account API Token (wajib, jangan dilewati)

Cloudflare dipakai untuk dua hal yang sering diminta belakangan:

```
1. HOSTING tanpa domain  → https://<nama-server>.pages.dev  dan  workers.dev
2. REMOTE VIEW ke browser → onboarding pihak ke-3, login akun, OTP, CAPTCHA
   (lihat langkah 3 poin 3 — tanpa Tailscale di HP pemakai)
```

Kalau akun/token ini belum ada di langkah 0, langkah 3 akan berhenti.

**Yang dibuat:**

```
[ ] Akun Cloudflare  → dash.cloudflare.com → Sign up
                       Pakai Gmail pola A.1 (cli.<nama>.<nick>.<lokasi>@gmail.com)
                       Kalau ini server KLIEN: akun milik klien, bukan akun bos
[ ] Account ID       → halaman Overview akun → salin "Account ID" (32 karakter)
[ ] Account API Token → Manage Account → API Tokens → Create Token
                        (bukan Global API Key, bukan user token pribadi)
```

**Izin yang dicentang (pilih satu per satu, jangan pakai template saja):**

```
ACCOUNT
  Cloudflare Pages         : Edit     ← pages.dev (hosting + remote view)
  Workers Scripts          : Edit     ← workers.dev
  Workers KV Storage       : Edit     ← menyimpan konfigurasi & URL tunnel
  Cloudflare Tunnel        : Edit     ← tunnel remote view
  Account Settings         : Read     ← baca Account ID & batas paket
  Account Analytics        : Read     ← opsional
  Workers R2 Storage       : Edit     ← kalau perlu simpan file/gambar
  D1                       : Edit     ← kalau perlu database
  Queues                   : Edit     ← kalau perlu antrian

ZONE — hanya kalau akun ini punya domain
  Zone                     : Read
  DNS                      : Edit
  SSL and Certificates     : Edit
  Workers Routes           : Edit
  Zone Settings            : Edit
```

**Yang TIDAK boleh dicentang** (bukan karena pelit, tapi karena bisa melebar sendiri):

```
Account Settings : Edit    → bisa mengubah anggota akun
API Tokens       : Edit    → bisa membuat token baru tanpa sepengetahuan bos
Billing          : apa pun  → jangan sama sekali
```

**Batasi token:** Account Resources → Include → akun itu saja.
Client IP Filtering opsional (isi IP server kalau IP-nya tetap). TTL: kosongkan
(tanpa kedaluwarsa) atau 1 tahun.

**Simpan (di luar repo, mode 600):**

```bash
# ~/.hermes/.env  (dan .env tiap profil kalau perlu)
CLOUDFLARE_API_TOKEN=***
CLOUDFLARE_ACCOUNT_ID=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

Dengan dua variabel itu, `wrangler` langsung bisa deploy tanpa `wrangler login`:

```bash
export CLOUDFLARE_API_TOKEN=***
export CLOUDFLARE_ACCOUNT_ID=xxx
npx wrangler pages deploy . --project-name <nama-server>
```

**Verifikasi token sebelum lanjut ke langkah 3:**

```bash
curl -s -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
  "https://api.cloudflare.com/client/v4/accounts/$CLOUDFLARE_ACCOUNT_ID/tokens/verify"

curl -s -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
  "https://api.cloudflare.com/client/v4/accounts/$CLOUDFLARE_ACCOUNT_ID/pages/projects"
```

Hasil pertama harus `"status":"active"`; hasil kedua tidak boleh `Authentication error`.

> **Satu token per akun/klien.** Jangan memakai satu token untuk semua klien —
> kalau bocor, semua ikut berisiko. Kalau kerja sama berhenti, cabut tokennya.

Semua kredensial (password, API key, token) disimpan **di luar repo**. Kalau
sampai masuk repo lalu repo ter-push, kredensial itu dianggap bocor.

---

## B. Pasang Ubuntu Server

### Yang perlu diunduh

```
Ubuntu Server 24.04 LTS  →  https://ubuntu.com/download/server
Rufus (Windows) atau balenaEtcher  →  untuk membuat USB bootable
```

### Saat instalasi — jawab seperti ini

| Pertanyaan installer | Jawaban |
|---|---|
| Nama & server name | **tslconsulting** (harus sama dengan username SSH) |
| Username | **tslconsulting** |
| Password | password yang kuat, catat |
| Install OpenSSH server | **YA — centang** |
| Docker / snaps | bebas; `1-*` script memasang Docker sendiri |

> **Penting:** username **harus `tslconsulting`**. Script `1-*` membuat user itu
> untuk akses remote. Kalau installer sudah membuatnya, script akan memakai yang ada.

---

## C. Pasang Hermes blank slate

Pilih **satu** sesuai OS mesin yang dipakai. Jangan pasang dua kali.

### C.1 Linux / Ubuntu Server

Jalankan **di terminal Ubuntu** (bukan lewat SSH):

```bash
curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash
```

### C.2 macOS

Buka **Terminal** (jangan pakai `sudo`), lalu:

```bash
curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash
```

### C.3 Windows 10 / 11 — native, tanpa WSL

Buka **PowerShell** atau Windows Terminal (tidak perlu admin), lalu:

```powershell
iex (irm https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.ps1)
```

Pemasang menaruh Hermes di `%LOCALAPPDATA%\hermes`, menambahkan `hermes` ke
PATH pengguna, dan **terminal harus ditutup lalu dibuka lagi** agar perintah
`hermes` dikenali.

> **Untuk ketiga OS:** selalu benar kan jam lebih dulu. Di Ubuntu/macOS:
> `sudo timedatectl set-timezone Asia/Jakarta` (Linux) atau
> System Settings → General → Date & Time (macOS). Di Windows:
> Settings → Time & language → Date & time → **Time zone: (UTC+07:00) Jakarta**.
> Kalau zona waktu salah, semua jadwal cron akan meleset 7 jam.

> Kalau tautan di atas berubah, ambil yang berlaku dari
> https://hermes-agent.nousresearch.com/docs/getting-started/installation
> dan **cek dulu isi skripnya** sebelum dijalankan
> (`curl -fsSL <url> -o /tmp/x.sh && less /tmp/x.sh`).

### Pilih model saat pertama dijalankan

```
Model yang dipakai : OpenRouter DeepSeek (daftar pakai Continue with Google)
Cara memilih       : jalankan `hermes` lalu ikuti pemilih model,
                     pilih provider OpenRouter → model DeepSeek
Jangan pakai       : Focused-Deepseek (project disiapkan, dipasang di langkah 3)
                     Claude-Proof (workspace disiapkan, dipasang di langkah 3)
```

Kalau ingin tahap awal tanpa biaya, boleh pakai model gratis lebih dulu — tapi
**target langkah 0 adalah Hermes jalan dengan OpenRouter DeepSeek**, karena
liputan `3-switch-focused-deepseek.md` menganggap model itu sudah aktif.

### Verifikasi sebelum lanjut

```bash
hermes --version          # harus keluar nomor versi, bukan "command not found"
timedatectl               # Linux: Time zone harus Asia/Jakarta (WIB, +0700)
```

```powershell
# Windows
hermes --version
Get-TimeZone | Select-Object Id      # harus: SE Asia Standard Time (WIB)
```

Kalau dua pemeriksaan ini belum benar, **jangan lanjut ke Langkah 1**.

---

## D. Perangkat fisik yang wajib ada

Script tidak bisa bekerja tanpa ini. Siapkan **sebelum** mulai:

```
[ ] Kabel HDMI + Monitor  — minimal sampai instalasi selesai; setelah server
                            jalan dan SSH bisa, monitor tidak dipakai lagi
[ ] Keyboard USB          — keyboard bawaan laptop bermasalah di installer
[ ] Kemampuan Wi-Fi / LAN — salah satu wajib ada:
       - Wi-Fi bawaan mesin, ATAU
       - adapter Wi-Fi USB yang didukung Ubuntu
       - kabel LAN (paling stabil, langsung terdeteksi installer)
[ ] Flashdisk ≥ 8 GB      — untuk media instalasi Ubuntu Server LTS
```

> **Kalau mesin tidak punya Wi-Fi dan tidak ada kabel LAN**, instalasi tidak bisa
> menyelesaikan pembaruan paket. Sediakan adapter Wi-Fi USB atau kabel LAN.

---

## E. Set jam ke WIB — WAJIB, jangan dilewati

Ini yang paling sering terlewat dan akibatnya berantakan: **semua jadwal cron
jadi meleset 7 jam**, dan pesan terjadwal terkirim di jam yang salah.

```bash
sudo timedatectl set-timezone Asia/Jakarta
timedatectl
```

Keluaran yang benar:

```
               Local time: ... WIB
           Time zone: Asia/Jakarta (WIB, +0700)
```

> Di Windows/Mac, zona waktu diatur lewat Settings sistem masing-masing.
> Script `1-deep-win-powershell.ps1` dan `1-deep-mac-spotlightterminal.sh`
> tidak mengubah zona waktu — atur manual sebelum menjalankan Langkah 2.

---

## Checklist langkah 0

Centang satu per satu. Jangan mulai Langkah 1 sebelum semuanya tercentang.

### Urutan kerja — kerjakan dari atas ke bawah

```
a. [ ] Gmail + akun lainnya — urutan ini, SEMUA lewat "Continue with Google"
       Gmail pola cli.<nama>.<nick>.<lokasi>@gmail.com
       + Groq
       + OpenRouter
       + Cloudflare (+ Account API Token, lihat A.2.1)
       + GitHub (repo private "Pull Issue Content")
       + Project di Focused-Deepseek   (25% budget — fokus kerucut bisnis)
       + Workspace di Claude-Proof     (75% budget — dipercepat + diunbloat)
       → semua kredensial dicatat di luar repo

b. [ ] Ubuntu Server 24.04 LTS terpasang
       dari flashdisk, installer resmi

c. [ ] Username sistem = tslconsulting
       harus sama persis, huruf kecil semua

d. [ ] OpenSSH server DICENTANG saat instalasi
       kalau terlewat: sudo apt install openssh-server

e. [ ] Ganti zona waktu ke Jakarta
       sudo timedatectl set-timezone Asia/Jakarta
       timedatectl  → harus "Asia/Jakarta (WIB, +0700)"

f. [ ] Hermes terpasang + model OpenRouter DeepSeek
       catatan: pakai OpenRouter DeepSeek, BUKAN Focused-Deepseek / Claude-Proof
       catatan: Focused-Deepseek (25%) & Claude-Proof (75%) hanya disiapkan
                (project/workspace + key), belum dipasang sebagai model di langkah 0
```

### Rincian

```
[ ] Gmail khusus sudah dibuat + 2FA aktif + kode cadangan disimpan
[ ] Groq: akun Continue with Google + API key sudah ada (STT bahasa "id")
[ ] OpenRouter: akun Continue with Google + API key sudah ada
[ ] Cloudflare: akun Continue with Google (akun klien, bukan akun bos)
[ ] Account ID Cloudflare sudah dicatat
[ ] Account API Token Cloudflare sudah dibuat + izin A.2.1 dicentang
[ ] Token Cloudflare sudah diuji (tokens/verify = active, pages/projects bisa dibaca)
[ ] GitHub: akun Continue with Google + repo private "Pull Issue Content" ada
[ ] Project di Focused-Deepseek (DeepSeek, fokus kerucut bisnis) sudah dibuat — 25% budget
[ ] Workspace di Claude-Proof (Claude, dipercepat + diunbloat) sudah dibuat — 75% budget
[ ] Claude-Proof: Fast Mode aktif di akun (bukan di server)
[ ] Batas/kredit Claude-Proof dicatat
[ ] Key Claude-Proof diuji: satu panggilan model berhasil, bukan 401/403
[ ] Prompt caching Anthropic disiapkan (cache_control + ttl 1h di 3-switch 4.b)
[ ] Ubuntu Server 24.04 LTS terpasang
[ ] Username sistem = tslconsulting
[ ] OpenSSH server dicentang saat instalasi
[ ] Hermes blank slate terpasang (`hermes --version` menjawab)
[ ] Model OpenRouter DeepSeek sudah dipilih dan bisa chat
[ ] timedatectl menunjukkan Asia/Jakarta  ← WAJIB
[ ] Kabel HDMI + monitor tersedia
[ ] Keyboard USB tersedia
[ ] Wi-Fi / kabel LAN tersedia dan tersambung
[ ] Flashdisk instalasi tersedia
[ ] Password sistem dicatat di tempat aman (bukan di repo)
```

---

## Setelah semua tercentang

```
Langkah 1  →  1-deep-linubu-terminal.sh     (Linux/Ubuntu, superuser)
              1-deep-win-powershell.ps1      (Windows, admin)
              1-deep-mac-spotlightterminal.sh (Mac, sudo)

Langkah 2  →  2-allin-linubu.sh              (Linux/Ubuntu; jalankan 2a–2e lalu 2f = gateway Telegram)
              Windows/macOS: belum ada jalur otomatis — lihat README

Langkah 3  →  3-switch-focused-deepseek.md   (AFTER TELEGRAM ONLY!! gateway Telegram harus sudah configured)
Langkah 4  →  4-mandatory-offer.md           (opsional)
```
