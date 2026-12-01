#!/usr/bin/env bash
# Cài Xưởng phim từ GitHub bằng MỘT lệnh (macOS / Linux / WSL) — dán vào Terminal:
#   curl -fsSL https://raw.githubusercontent.com/tuannhh/xuong-phim/main/install.sh | bash
# Việc làm: hỏi chỗ đặt thư mục xưởng → cài git nếu thiếu → tải mã nguồn (git clone; có rồi thì cập nhật)
#   → chạy setup.sh (hỏi thư mục lưu phim, chỗ cài giọng đọc VieNeu, tự mở khi đăng nhập; cài mọi phần mềm còn thiếu).
# Biến tuỳ chọn: XUONG_DIR (thư mục xưởng), XUONG_REPO (địa chỉ git), XUONG_YES=1 (không hỏi, lấy mặc định) + các biến của setup.sh.
# Toàn bộ nằm trong main() gọi ở dòng cuối: tải dở giữa chừng thì bash không chạy nửa script. Câu hỏi đọc từ /dev/tty (stdin là script).
set -euo pipefail

main() {
  local repo="${XUONG_REPO:-https://github.com/tuannhh/xuong-phim.git}" ask=0 dir a
  if [ "${XUONG_YES:-}" != 1 ] && { : </dev/tty; } 2>/dev/null; then ask=1; fi
  printf '\n\033[1;33mXưởng phim — cài đặt\033[0m\n'
  dir="${XUONG_DIR:-$HOME/Xuong-phim}"
  if [ "$ask" = 1 ]; then
    printf 'Thư mục đặt xưởng (mã nguồn + các series phim). Nên chọn ổ còn nhiều chỗ trống.\n  Enter = %s\n  > ' "$dir" >/dev/tty
    IFS= read -r a </dev/tty || a=""
    a="${a%\"}"; a="${a#\"}"; [ -n "${a// /}" ] && dir="$a"
  fi
  case "$dir" in "~"*) dir="$HOME${dir:1}";; esac
  case "$dir" in /*) dir="${dir%/}";; *) echo "✗ Cần đường dẫn đầy đủ, ví dụ ~/Xuong-phim (đang là: $dir)"; exit 1;; esac

  if ! command -v git >/dev/null 2>&1; then
    if [ "$(uname -s)" = Darwin ]; then
      echo "→ Máy Mac chưa có git: bật bộ công cụ dòng lệnh của Apple (cửa sổ cài đặt sẽ hiện ra)."
      xcode-select --install 2>/dev/null || true
      echo "  Cài xong bộ công cụ thì chạy lại lệnh cài này."; exit 1
    elif command -v apt-get >/dev/null 2>&1; then
      echo "→ Cài git (apt, có thể hỏi mật khẩu)"
      local sudo=""; [ "$(id -u)" -ne 0 ] && sudo="sudo"
      $sudo apt-get update && $sudo apt-get install -y git curl ca-certificates
    else
      echo "✗ Thiếu git — cài git rồi chạy lại."; exit 1
    fi
  fi

  if [ -d "$dir/.git" ]; then
    echo "→ Đã có xưởng ở $dir — cập nhật bản mới (git pull)"
    git -C "$dir" pull --ff-only || echo "  ! Không cập nhật được (có sửa đổi riêng?) — cài tiếp với bản đang có."
  else
    if [ -d "$dir" ] && [ -n "$(ls -A "$dir" 2>/dev/null)" ]; then echo "✗ Thư mục $dir đã có file khác — chọn thư mục trống hoặc thư mục mới."; exit 1; fi
    echo "→ Tải mã nguồn vào $dir"
    git clone "$repo" "$dir"
  fi

  # cài thẳng trên máy (không Docker) → start.sh khỏi hỏi lại cách chạy
  echo thang > "$dir/.xuong-mode"
  if [ "$ask" = 1 ]; then bash "$dir/setup.sh" </dev/tty; else bash "$dir/setup.sh" </dev/null; fi
  printf '\n\033[1;32mXong. Mở xưởng: bash "%s/start.sh"  →  http://localhost:4710\033[0m\n' "$dir"
}

main "$@"
