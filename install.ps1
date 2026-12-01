# Cài Xưởng phim từ GitHub bằng MỘT lệnh (Windows 10/11) — dán vào PowerShell:
#   powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/tuannhh/xuong-phim/main/install.ps1 | iex"
# Việc làm: hỏi chỗ đặt thư mục xưởng → cài Git nếu thiếu → tải mã nguồn (git clone; có rồi thì cập nhật)
#   → chạy setup.ps1 (hỏi thư mục lưu phim, chỗ cài giọng đọc VieNeu, tự mở khi đăng nhập; cài mọi phần mềm còn thiếu)
#   → tạo lối tắt "Xưởng phim" trên màn hình.
# Biến tuỳ chọn: XUONG_DIR (thư mục xưởng), XUONG_REPO (địa chỉ git), XUONG_YES=1 (không hỏi, lấy mặc định),
#   XUONG_SHORTCUT=0 (không tạo lối tắt trên màn hình) + các biến của setup.ps1.
# Dùng qua `irm | iex` (không dựa vào đường dẫn của chính file này; không dùng `exit` để khỏi đóng cửa sổ PowerShell).
# KHÔNG lưu file này có BOM: irm giữ nguyên BOM và iex báo lỗi cú pháp ở dòng đầu. Đã clone sẵn thì chạy setup.cmd thay cho file này.
& {
  $ErrorActionPreference = 'Stop'
  [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
  $repo = if ($env:XUONG_REPO) { $env:XUONG_REPO } else { 'https://github.com/tuannhh/xuong-phim.git' }
  $ask = ($env:XUONG_YES -ne '1') -and [Environment]::UserInteractive -and -not [Console]::IsInputRedirected
  function Has($c) { [bool](Get-Command $c -ErrorAction SilentlyContinue) }
  function Update-SessionPath { $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User') }

  Write-Host ''
  Write-Host 'Xưởng phim — cài đặt' -ForegroundColor Yellow
  $def = if ($env:XUONG_DIR) { $env:XUONG_DIR } else { Join-Path $HOME 'Xuong-phim' }
  $dir = $def
  if ($ask) {
    Write-Host "Thư mục đặt xưởng (mã nguồn + các series phim). Nên chọn ổ còn nhiều chỗ trống, ví dụ D:\Xuong-phim"
    $a = Read-Host "  Enter = $def"
    if ($a.Trim()) { $dir = $a.Trim().Trim('"') }
  }
  if ($dir.StartsWith('~')) { $dir = Join-Path $HOME $dir.Substring(1).TrimStart('\', '/') }
  if (-not [IO.Path]::IsPathRooted($dir)) { throw "Cần đường dẫn đầy đủ, ví dụ D:\Xuong-phim (đang là: $dir)" }
  $dir = [IO.Path]::GetFullPath($dir)

  if (-not (Has 'git')) {
    if (-not (Has 'winget')) { throw 'Máy chưa có Git và winget — cài Git (https://git-scm.com/download/win) rồi chạy lại lệnh này.' }
    Write-Host '> Cài Git (winget)...'
    & winget install -e --id Git.Git --accept-package-agreements --accept-source-agreements --silent
    Update-SessionPath
    if (-not (Has 'git')) { throw 'Đã cài Git nhưng cửa sổ này chưa nhận — mở cửa sổ PowerShell MỚI rồi chạy lại lệnh cài.' }
  }

  if (Test-Path (Join-Path $dir '.git')) {
    Write-Host "> Đã có xưởng ở $dir — cập nhật bản mới (git pull)"
    & git -C $dir pull --ff-only
    if ($LASTEXITCODE -ne 0) { Write-Host '  ! Không cập nhật được (có sửa đổi riêng?) — cài tiếp với bản đang có.' -ForegroundColor DarkYellow }
  } else {
    if ((Test-Path $dir) -and (Get-ChildItem $dir -Force | Select-Object -First 1)) { throw "Thư mục $dir đã có file khác — chọn thư mục trống hoặc thư mục mới." }
    Write-Host "> Tải mã nguồn vào $dir"
    & git clone $repo $dir
    if ($LASTEXITCODE -ne 0) { throw 'git clone lỗi — kiểm tra mạng rồi chạy lại.' }
  }

  # cài thẳng trên máy (không Docker) → start.cmd khỏi hỏi lại cách chạy
  Set-Content (Join-Path $dir '.xuong-mode') 'thang' -Encoding ascii
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir 'setup.ps1')
  if ($LASTEXITCODE -ne 0) { throw "Cài đặt dừng giữa chừng (xem lỗi ở trên). Sửa xong chạy lại: $dir\setup.cmd" }

  if ($env:XUONG_SHORTCUT -ne '0') { try {
    $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Xưởng phim.lnk'
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
    $s.TargetPath = Join-Path $dir 'start.cmd'; $s.WorkingDirectory = $dir; $s.Description = 'Mở Xưởng phim (http://localhost:4710)'
    $s.Save()
    Write-Host "  OK  lối tắt trên màn hình: $lnk" -ForegroundColor Green
  } catch { Write-Host "  ! Không tạo được lối tắt trên màn hình: $($_.Exception.Message)" -ForegroundColor DarkYellow } }
  Write-Host ''
  Write-Host "Xong. Mở xưởng: bấm đúp 'Xưởng phim' trên màn hình (hoặc $dir\start.cmd) -> http://localhost:4710" -ForegroundColor Green
}
