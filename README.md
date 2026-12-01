# Xưởng phim — series phim ngắn cho mạng xã hội

Sản xuất series phim ngắn (TikTok/Reels/Shorts) bằng Claude Code: ý tưởng → kế hoạch từng tập → kịch bản → storyboard → lời đọc tiếng Việt → chuyển động Remotion → SFX + nhạc → MP4. Hình bằng code/vector, cộng ảnh thật trong tư liệu người dùng đưa vào (không ảnh AI).

## Cài trên máy mới

**Nhanh nhất: một lệnh.** Lệnh này tự tải mã nguồn từ GitHub rồi cài mọi phần mềm và thư viện còn thiếu, kể cả giọng đọc VieNeu.

Windows 10/11 — dán vào PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/tuannhh/xuong-phim/main/install.ps1 | iex"
```

macOS / Linux / WSL — dán vào Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/tuannhh/xuong-phim/main/install.sh | bash
```

Bộ cài không cố định ổ đĩa nào mà hỏi người dùng. Bấm Enter để giữ mặc định; chạy lại thì mặc định là lựa chọn lần trước.

1. **Thư mục đặt xưởng** (mã nguồn và các series). Mặc định `~/Xuong-phim`; nên chọn ổ còn nhiều chỗ trống.
2. **Thư mục lưu phim thành phẩm**. Mặc định `Xưởng phim - Thành phẩm` nằm cạnh thư mục xưởng; đổi lại được ở trang Thiết lập.
3. **Thư mục cài giọng đọc VieNeu**, cần khoảng 6 GB cho môi trường Python và model giọng (model nằm trong `<VieNeu>/hf-cache`). Mặc định `VieNeu-TTS` cạnh thư mục xưởng.
4. Có **tự mở xưởng khi đăng nhập máy** hay không.

Ổ nào còn dưới 10 GB trống thì bộ cài cảnh báo. Trên Windows, bộ cài tạo thêm lối tắt **Xưởng phim** trên màn hình. Muốn cài không hỏi gì (máy chủ, kịch bản tự động): đặt `XUONG_YES=1` cùng các biến `XUONG_DIR`, `XUONG_PHIM_DIR`, `VIENEU_DIR` và `XUONG_AUTOSTART=1|0`.

**Hoặc tự clone rồi chạy bộ cài.** Cách này hỏi các câu 2–4 ở trên. Cài thẳng lên máy nhanh hơn Docker (xem bảng dưới).

| Máy | Cách cài |
|---|---|
| macOS (Apple Silicon hoặc Intel) | mở Terminal, chạy 2 lệnh dưới |
| Linux (Ubuntu/Debian) | như trên (sẽ hỏi mật khẩu để cài gói hệ thống) |
| Windows 10/11 | **chạy thẳng trên Windows, không cần WSL** — xem mục "Windows" ngay dưới. (Vẫn có thể dùng WSL2 + Ubuntu rồi chạy 2 lệnh dưới **trong thư mục nhà của Ubuntu** `~`, không clone vào `/mnt/c/…` vì chậm hơn nhiều) |

```bash
git clone https://github.com/tuannhh/xuong-phim.git ~/social-series-studio
cd ~/social-series-studio && bash start.sh
```

`start.sh` hỏi một lần: **1) chạy thẳng** (khuyên dùng, tự chạy `setup.sh` nếu máy thiếu phần mềm) hay **2) Docker**; lần sau gõ lại `bash start.sh` là mở luôn. Đổi cách chạy: `bash start.sh --chon`. Trên Windows không muốn cài WSL: bấm đúp `Mo Xuong phim (Docker - Windows).cmd` (cần Docker Desktop).

Cuối cùng `setup.sh` **dựng thử một tập mẫu ~9 giây** (`pnpm thu-may`): ra được MP4 nghĩa là cả dây chuyền (giọng đọc → âm thanh → hình → MP4) chạy được trên máy đó, kèm thời gian so với máy gốc. Chạy lại bất cứ lúc nào: `pnpm thu-may`.

Mọi thư viện đều ghim phiên bản (`pnpm-lock.yaml`, `uv.lock`, VieNeu bản 3.8.5, Remotion 4.0.290 tự tải đúng bản Chrome headless của nó) nên máy nào cài xong cũng chạy cùng một bộ mã như máy gốc.

`setup.sh` tự cài mọi thứ còn thiếu (chạy lại bao nhiêu lần cũng được): Homebrew (nếu chưa có — sẽ hỏi mật khẩu máy), git, Node, pnpm, uv, ffmpeg, thư viện Node/Python, font, kho SFX, Chrome headless cho Remotion, giọng đọc VieNeu + lệnh `tts-vi`, skill `/series`, Claude Code CLI. Cuối cùng chạy `pnpm doctor` để kiểm tra. Còn một việc tự làm: đăng nhập `claude` (gõ `claude` rồi `/login`).

Mở thư mục này bằng Claude Desktop (tab Code) cũng được: nếu máy chưa cài đủ, Claude tự nhận ra (hook trong `.claude/settings.json`) và chạy `setup.sh` giúp.

Muốn Gemini làm giọng dự phòng: điền đường dẫn file khoá vào `tools/tts-vi/config.env` (không commit).

### Windows (chạy thẳng, không WSL)

```powershell
git clone https://github.com/tuannhh/xuong-phim.git
cd xuong-phim
.\setup.cmd      # cài mọi thứ còn thiếu bằng winget (Git, Node ≥ 20, uv, ffmpeg) + pnpm, thư viện, Chrome headless, giọng VieNeu, skill /series, Claude CLI; cuối cùng dựng thử tập mẫu
.\start.cmd      # mở trang http://localhost:4710 (lần đầu hỏi chạy thẳng hay Docker; --chon để đổi)
```

Cả hai bấm đúp được. Cần Windows 10 21H1+/11 có `winget` (App Installer). `setup.cmd` chạy lại bao nhiêu lần cũng được. Nên để repo ở ổ nhanh (SSD) và ngoài thư mục bị đồng bộ/diệt virus quét liên tục. Giọng VieNeu cài vào thư mục người dùng chọn lúc cài: mặc định `VieNeu-TTS` cạnh thư mục xưởng, hoặc biến `VIENEU_DIR`. Nếu đã có `tools\tts-vi\config.env` thì mặc định là thư mục ghi trong file đó. Bật "Tự mở khi đăng nhập máy" ở trang Thiết lập hoạt động trên Windows (tệp `.vbs` trong thư mục Startup).

Nếu Chrome headless báo thiếu `chrome-headless-shell.exe`: phần mềm diệt virus đã xoá nó — thêm `node_modules\.remotion` vào danh sách loại trừ rồi chạy lại `setup.cmd`.

## Chạy bằng Docker (không cần cài từng phần mềm)

Docker trên Mac/Windows chạy trong máy ảo nên **chậm hơn** cài thẳng. Đo trên MacBook Pro M1 Pro (22/11/2026): đọc giọng chậm ~8 lần, vẽ hình ~1,8 lần, một tập 90 giây mất ~12 phút thay vì khoảng 4–5 phút. Chỉ nên dùng khi không cài thẳng được; trên máy chủ Linux thì Docker gần như không chậm hơn.

Cần Docker Desktop. Lần build đầu tải khoảng vài GB (VieNeu, Chrome headless, Claude CLI).

```bash
cp .env.example .env      # sửa: thư mục phim, thư mục tư liệu, mã đăng nhập Claude
docker compose up -d --build
```

Mở http://localhost:4710. Dữ liệu nằm ngoài container: `series/` (gắn từ repo), thư mục phim (`XUONG_OUTPUT_DIR`), thư mục tư liệu (`TU_LIEU_DIR`, chỉ đọc, cùng đường dẫn như máy thật), cấu hình Drive và model giọng đọc (volume Docker). Nút AI trong Docker đăng nhập bằng `CLAUDE_CODE_OAUTH_TOKEN` (lấy bằng `claude setup-token` trên máy thật) hoặc `ANTHROPIC_API_KEY`.

## Dùng

- **Trang web:** `pnpm web` (hoặc Docker) → http://localhost:4710 — điền đề bài, chọn nguồn nội dung (AI tự tìm / kết hợp / chỉ tư liệu của bạn: kéo thả Word, PDF, PowerPoint, Excel, ảnh; dán link Google Drive; đường dẫn trên máy), duyệt kế hoạch → kịch bản + storyboard (sửa lời thoại ngay trên trang) → phim.
- **Thêm tập giữa chừng:** trang series → "+ Thêm tập cho series": số tập, nội dung mới, nguồn + tư liệu riêng cho đợt đó. Giữ nguyên nhân vật và cấu hình; AI chỉ lập kế hoạch tập mới (đánh số nối tiếp), tập cũ không bị đụng tới.
- **Nhân bản series:** nút "Nhân bản" → series mới độc lập, giữ nhân vật + phong cách + watermark + nhạc, đổi chủ đề, số tập, thời lượng, khổ hình.
- **Phim thành phẩm** được gom về một chỗ: `~/Movies/Xưởng phim/<tên series>/EP01 - <tiêu đề>.mp4` (đổi ở trang "Thiết lập"). Trang Thiết lập cũng là nơi kết nối Google Drive (đẩy phim lên, lấy tư liệu về).
- **AI viết kịch bản:** trang Thiết lập → chọn **Claude Code** hoặc **Codex**, model + mức suy nghĩ (effort) cho từng việc (lập kế hoạch, viết tập, sửa tập, gợi ý). Mặc định Claude: Opus medium cho kế hoạch, Sonnet medium cho viết/sửa, Haiku cho gợi ý. Danh sách model Codex lấy thẳng từ Codex trên máy (có model mới thì bấm "Cập nhật danh sách"). Codex cần `npm i -g @openai/codex` + `codex login`; chỉ dùng khi chạy thẳng (không có trong Docker).
- **Tự mở khi bật máy:** trang Thiết lập → bật "Tự mở khi đăng nhập máy" (macOS LaunchAgent / Linux systemd) — hoặc `node tools/autostart.mjs on|off|status`. Sau khi cập nhật mã: `node tools/autostart.mjs restart` (khi không có việc đang chạy).
- **Chạy ngay khi bật máy (Windows, chưa cần đăng nhập):** trang Thiết lập → "Chạy ngay khi bật máy" (Windows hỏi quyền quản trị một lần). Xưởng chạy nền bằng tài khoản của bạn, không lưu mật khẩu; điều khiển từ điện thoại bằng hai mục dưới.
- **Telegram:** tạo bot với @BotFather, dán mã vào trang Thiết lập, mở bot và gửi mã liên kết. Dựng xong / lỗi là bot nhắn kèm nút bước tiếp theo. Làm trọn quy trình trên điện thoại: `/seriesmoi` (tạo series mới hoàn toàn — chọn dàn nhân vật nhân viên MISA áo polo vàng / văn phòng / không nhân vật — hoặc nhân bản series có sẵn), `/kehoach` (duyệt tập, góp ý kế hoạch), `/tap 11` (xem storyboard, duyệt dựng phim, góp ý sửa, đọc kịch bản), `/xem 11` (gửi phim về điện thoại), `/baidang 11` (bài đăng mạng xã hội), `/duyetkb` (duyệt kịch bản toàn bộ rồi sản xuất toàn bộ), `/dang 11` + `/lichdang` (đăng / hẹn đăng lên mạng xã hội), `/nhanvat`, `/suagiong 11`, `/trangthai`, `/huy`… (gõ `/giup`).
- **Sản xuất toàn bộ:** trên trang series, thẻ "Sản xuất toàn bộ" cho AI viết kịch bản lần lượt mọi tập đã duyệt kế hoạch, rồi "Duyệt kịch bản toàn bộ" (storyboard + lời thoại mọi tập trên một trang). Duyệt hết, xưởng hỏi có sản xuất toàn bộ không — bấm là dựng lần lượt từng tập. Sửa đề bài (watermark, nhân vật, màu) thì tập đã dựng hiện "cần dựng lại" kèm lý do; bản dựng mới luôn đè bản cũ (cả trong thư mục phim chung).
- **Đăng lên mạng xã hội:** Thiết lập → Mạng xã hội: tạo ứng dụng Meta (Facebook Reels + Instagram), bật YouTube Data API cho OAuth client Google (dùng chung với Drive), tạo ứng dụng TikTok — trang có hướng dẫn từng bước. Ở mỗi tập đã có phim: chọn một hoặc nhiều kênh, duyệt / sửa nội dung (điền sẵn bài đăng AI), đăng ngay hoặc hẹn giờ; trang series có "Hẹn đăng nhiều tập"; trang Lịch đăng để sửa / huỷ. Hẹn giờ cần máy đang bật. Giới hạn của nền tảng: Facebook Reels tối đa 90 giây; ứng dụng TikTok chưa được TikTok duyệt chỉ đăng thẳng được ở chế độ "Chỉ mình tôi"; cách mặc định là **"Nhắc qua Telegram"**: đến giờ hẹn, bot gửi video (quá 50 MB thì tự nén) + nội dung đăng về điện thoại để bạn tự đăng trên ứng dụng TikTok (hộp thư TikTok của ứng dụng Sandbox không hiện với tài khoản công khai). Xưởng không tự đăng khi bạn chưa bấm / đặt lịch.
- **Bài đăng mạng xã hội:** dựng xong một tập, AI viết sẵn hai bản bài đăng bám kịch bản và thông điệp series — bản ngắn (dưới 100 từ) và bản dài (dưới 300 từ). Trên trang có nút Chép; file `… - Bài đăng.txt` nằm cạnh MP4 trong thư mục phim; bot Telegram tự gửi (hoặc `/baidang 11`). Model viết bài đổi ở Thiết lập AI (vai trò "Viết bài đăng mạng xã hội").
- **Series của bạn không lên GitHub:** `series/` chỉ giữ video hướng dẫn; series bạn tạo nằm trên máy (sao lưu bằng Google Drive / thư mục phim chung).
- **Video hướng dẫn:** `series/huong-dan-xuong-phim` (16:9, ảnh chụp thật của trang). Giao diện đổi → `node tools/huong-dan/chup.mjs` rồi `pnpm ep series/huong-dan-xuong-phim/episodes/ep01 all`.
- **Chat:** mở Claude Code trong thư mục này, gõ `/series` + ý tưởng.

## Tài liệu

`memory-bank/` (tri thức dự án, đọc trước khi sửa) · `CLAUDE.md` · `skill/SKILL.md` · `docs/reference.md`.
