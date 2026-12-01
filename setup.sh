#!/usr/bin/env bash
# Cài Xưởng phim trên máy mới — chạy một lần sau khi clone (chạy lại bao nhiêu lần cũng được, bước nào có rồi thì bỏ qua):
#   bash setup.sh
# Cài: Homebrew (nếu thiếu, sẽ hỏi mật khẩu máy) → git, Node, pnpm, uv, ffmpeg → thư viện Node/Python → font, kho SFX,
#      Chrome headless cho Remotion → giọng đọc VieNeu + lệnh tts-vi → skill /series → Claude Code CLI (cho nút AI trên trang web).
# Đầu tiên hỏi: thư mục lưu phim, thư mục cài VieNeu, có tự mở khi đăng nhập không (Enter = mặc định; chạy lại thì mặc định = lựa chọn cũ).
# Biến tuỳ chọn: XUONG_YES=1 (không hỏi), XUONG_PHIM_DIR (thư mục phim), VIENEU_DIR (thư mục VieNeu), XUONG_AUTOSTART=1|0,
#               XUONG_SKIP_TTS=1 (bỏ giọng đọc), XUONG_SKIP_SKILL=1 (không gắn skill), XUONG_SKIP_CLAUDE=1 (không cài claude CLI),
#               XUONG_SKIP_THU=1 (không dựng thử tập mẫu ở cuối).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
say() { printf '\n\033[1;33m▶ %s\033[0m\n' "$*"; }
ok() { printf '  ✓ %s\n' "$*"; }
has() { command -v "$1" >/dev/null 2>&1; }

# ---- Chọn thư mục: người dùng tự đặt chỗ lưu phim + chỗ cài giọng đọc (không cố định ổ nào). Enter = giữ mặc định.
# Không hỏi khi XUONG_YES=1 hoặc không có bàn phím (chạy tự động) → lấy giá trị mặc định / biến môi trường.
ASK=0
if [ "${XUONG_YES:-}" != 1 ] && { : </dev/tty; } 2>/dev/null; then ASK=1; fi
PARENT="$(dirname "$ROOT")"
full_path() { # ~ → thư mục nhà; chỉ nhận đường dẫn tuyệt đối
  local p="$1"; p="${p#"${p%%[![:space:]]*}"}"; p="${p%"${p##*[![:space:]]}"}"; p="${p%\"}"; p="${p#\"}"
  case "$p" in "~"*) p="$HOME${p:1}";; esac
  case "$p" in /*) printf '%s' "${p%/}";; *) return 1;; esac
}
ask_path() { # $1 câu hỏi, $2 mặc định → in đường dẫn đã chọn
  [ "$ASK" = 1 ] || { printf '%s' "$2"; return; }
  printf '  %s\n' "$1" >/dev/tty
  local a f
  while true; do
    printf '    Enter = %s\n    > ' "$2" >/dev/tty; IFS= read -r a </dev/tty || a=""
    [ -z "${a// /}" ] && { printf '%s' "$2"; return; }
    if f="$(full_path "$a")"; then printf '%s' "$f"; return; fi
    printf '    ! Cần đường dẫn đầy đủ, ví dụ ~/Xuong-phim/Phim\n' >/dev/tty
  done
}
free_gb() { # dung lượng trống (GB) của ổ chứa $1 (thư mục chưa có → xét thư mục cha gần nhất)
  local p="$1"; while [ ! -e "$p" ] && [ "$p" != / ]; do p="$(dirname "$p")"; done
  df -Pk "$p" 2>/dev/null | awk 'NR==2 { printf "%d", $4/1048576 }' || true
}
CONF_DIR="${XUONG_CONFIG_DIR:-$HOME/.config/xuong-phim}"
cur_out="$(sed -n 's/.*"outputDir": *"\([^"]*\)".*/\1/p' "$CONF_DIR/settings.json" 2>/dev/null | head -1 || true)"
OUT_DIR="${XUONG_PHIM_DIR:-${cur_out:-$PARENT/Xưởng phim - Thành phẩm}}"
cur_vn="$(sed -n 's/^VIENEU_DIR=//p' tools/tts-vi/config.env 2>/dev/null | head -1 || true)"; case "$cur_vn" in "~"*) cur_vn="$HOME${cur_vn:1}";; esac
VN_DIR="${VIENEU_DIR:-${cur_vn:-$PARENT/VieNeu-TTS}}"

say "Chọn thư mục (Enter = giữ mặc định)"
echo "  Thư mục xưởng: $ROOT  (còn trống $(free_gb "$ROOT") GB)"
OUT_DIR="$(ask_path 'Thư mục lưu phim thành phẩm (MP4 + phụ đề của mọi series):' "$OUT_DIR")"
if [ "${XUONG_SKIP_TTS:-}" != 1 ]; then
  VN_DIR="$(ask_path 'Thư mục cài giọng đọc VieNeu (cần ~6 GB: Python + model giọng):' "$VN_DIR")"
  export VIENEU_DIR="$VN_DIR" # tools/tts-vi/install.sh dùng thư mục này (và ghi vào config.env)
fi
AUTO="${XUONG_AUTOSTART:-}"
if [ -z "$AUTO" ] && [ "$ASK" = 1 ]; then
  printf '  Tự mở xưởng mỗi khi đăng nhập máy (trang web luôn sẵn ở http://localhost:4710)? [C/k] ' >/dev/tty
  IFS= read -r a </dev/tty || a=""
  case "$a" in [kKnN]*) AUTO=0;; *) AUTO=1;; esac
fi
for p in "$ROOT" "$OUT_DIR" "$VN_DIR"; do
  g="$(free_gb "$p")"; [ -n "$g" ] && [ "$g" -lt 10 ] && echo "  ! Ổ của $p chỉ còn $g GB trống — nên chọn ổ còn ≥ 10 GB."
done
ok "phim → $OUT_DIR"
if [ "${XUONG_SKIP_TTS:-}" != 1 ]; then ok "VieNeu → $VN_DIR"; fi

OS="$(uname -s)"
say "Phần mềm hệ thống ($OS $(uname -m))"
if [ "$OS" = "Darwin" ]; then
  if ! has brew; then
    for p in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$p" ] && eval "$("$p" shellenv)"; done
  fi
  if ! has brew; then
    echo "  Chưa có Homebrew — cài bằng bộ cài chính thức (sẽ hỏi mật khẩu máy Mac)."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    for p in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$p" ] && eval "$("$p" shellenv)"; done
    has brew || { echo "  ✗ Cài Homebrew chưa xong — chạy lại: bash setup.sh"; exit 1; }
  fi
  ok "Homebrew $(brew --version | head -1 | cut -d' ' -f2)"
  need=()
  for t in git node pnpm uv ffmpeg; do has "$t" || need+=("$t"); done
  if has node && [ "$(node -p 'process.versions.node.split(".")[0]')" -lt 20 ]; then echo "  Node $(node -v) quá cũ — cần ≥ 20"; need+=(node); fi
  if [ ${#need[@]} -gt 0 ]; then echo "  Cài: ${need[*]}"; brew install "${need[@]}"; fi
elif [ "$OS" = "Linux" ]; then
  # Linux và Windows (WSL2, Ubuntu). Gói hệ thống giống Dockerfile: ffmpeg + thư viện Chrome headless của Remotion + font emoji.
  SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
  if has apt-get; then
    pkgs=(git ffmpeg curl ca-certificates xz-utils libnss3 libdbus-1-3 libatk1.0-0 libgbm-dev libxrandr2 libxkbcommon-dev libxfixes3
          libxcomposite1 libxdamage1 libatk-bridge2.0-0 libpango-1.0-0 libcairo2 libcups2 fonts-noto-color-emoji)
    # libasound2 đổi tên thành libasound2t64 trên Ubuntu 24.04
    if apt-cache show libasound2t64 >/dev/null 2>&1; then pkgs+=(libasound2t64); else pkgs+=(libasound2); fi
    miss=(); for p in "${pkgs[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || miss+=("$p"); done
    if [ ${#miss[@]} -gt 0 ]; then echo "  Cài gói hệ thống (có thể hỏi mật khẩu): ${miss[*]}"; $SUDO apt-get update && $SUDO apt-get install -y --no-install-recommends "${miss[@]}"; fi
  else
    echo "  ! Không có apt-get — tự cài git, ffmpeg, curl và thư viện Chrome headless (xem Dockerfile) rồi chạy lại."
  fi
  export PATH="$HOME/.local/bin:$PATH"
  has uv || curl -LsSf https://astral.sh/uv/install.sh | sh
  if ! has node || [ "$(node -p 'process.versions.node.split(".")[0]')" -lt 20 ]; then
    # Node 24 bản chính thức vào ~/.local (không cần quyền root, không đụng Node có sẵn của hệ thống)
    NODE_V=24.11.1; arch="$(uname -m)"; case "$arch" in x86_64) arch=x64;; aarch64|arm64) arch=arm64;; esac
    echo "  Cài Node $NODE_V vào ~/.local"
    curl -fsSL "https://nodejs.org/dist/v$NODE_V/node-v$NODE_V-linux-$arch.tar.xz" | tar -xJ -C "$HOME/.local" --strip-components=1
    hash -r
  fi
  has pnpm || npm install -g --prefix "$HOME/.local" pnpm@9.15.9
  grep -qs 'HOME/.local/bin' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
  case "$(pwd)" in /mnt/*) echo "  ! Thư mục đang ở ổ Windows (/mnt/…) — chạy rất chậm. Nên clone vào thư mục nhà của WSL (~/)";; esac
else
  echo "  ✗ Chỉ hỗ trợ macOS và Linux (Windows: dùng WSL)."; exit 1
fi
for t in git node pnpm uv ffmpeg; do has "$t" || { echo "  ✗ Thiếu $t"; exit 1; }; done
ok "git $(git --version | cut -d' ' -f3) · node $(node -v) · pnpm $(pnpm -v) · $(uv --version) · ffmpeg $(ffmpeg -version | head -1 | cut -d' ' -f3)"

# ghi thư mục phim vào ~/.config/xuong-phim/settings.json (trang Thiết lập đổi lại được)
ok "thư mục phim: $(node --input-type=module -e "import { setOutputDir } from './tools/output.mjs'; console.log(setOutputDir(process.argv[1]))" "$OUT_DIR")"

say "Thư viện Node (pnpm install)"
pnpm install --frozen-lockfile
say "Font tiếng Việt"
node tools/sync-fonts.mjs
say "Môi trường Python cho âm thanh (uv sync) + kho SFX"
uv sync
[ -n "$(ls assets/sfx/*.wav 2>/dev/null)" ] && ok "kho SFX đã có" || uv run tools/audio/sfx_bank.py
say "Chrome headless cho Remotion"
pnpm exec remotion browser ensure

if [ "${XUONG_SKIP_TTS:-}" != 1 ]; then
  say "Giọng đọc VieNeu + lệnh tts-vi"
  bash tools/tts-vi/install.sh
fi

if [ "${XUONG_SKIP_SKILL:-}" != 1 ]; then
  say "Skill /series cho Claude Code"
  dst="$HOME/.claude/skills/series"
  mkdir -p "$HOME/.claude/skills"
  if [ -L "$dst" ] || [ ! -e "$dst" ]; then ln -sfn "$ROOT/skill" "$dst"; ok "$dst → $ROOT/skill"
  else echo "  ! $dst là thư mục thật — không ghi đè. Xoá nó rồi chạy lại nếu muốn dùng skill của repo này."; fi
fi

if [ "${XUONG_SKIP_CLAUDE:-}" != 1 ]; then
  say "Claude Code CLI (cho nút AI trên trang web)"
  if has claude; then ok "claude $(claude --version 2>/dev/null | head -1)"
  else npm install -g @anthropic-ai/claude-code && ok "đã cài claude"; fi
  echo "  Nhớ đăng nhập một lần: chạy  claude  rồi gõ  /login"
fi

if [ "$AUTO" = 1 ]; then
  say "Tự mở xưởng khi đăng nhập máy"
  node tools/autostart.mjs on
elif [ "$AUTO" = 0 ]; then echo "  (Không tự mở khi đăng nhập — bật lại ở trang Thiết lập hoặc: node tools/autostart.mjs on)"; fi

say "Kiểm tra"
node tools/doctor.mjs
if [ "${XUONG_SKIP_TTS:-}" != 1 ] && [ "${XUONG_SKIP_THU:-}" != 1 ]; then
  say "Dựng thử một tập mẫu ~9 giây (kiểm tra cả dây chuyền + đo tốc độ máy)"
  node tools/doctor.mjs --thu
fi
printf '\nXong. Mở trang web: pnpm web  →  http://localhost:4710\n'
