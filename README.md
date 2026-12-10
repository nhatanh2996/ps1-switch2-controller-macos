# Giả lập PS1 (DuckStation) + Joy-Con 2 / Pro Controller 2 trên macOS

Bộ cài cho macOS Apple Silicon: DuckStation, OpenBIOS và SDL bridge của [switch2mac](https://github.com/Peterksharma/switch2mac) để dùng tay cầm Switch 2 qua Bluetooth.

**Repo này không chứa game và không chứa BIOS của Sony.** Bạn phải tự dump game từ đĩa của mình vào `games/`. `bios/openbios.bin` là OpenBIOS mã nguồn mở (MIT), xem [bios/OPENBIOS-NOTICE.md](bios/OPENBIOS-NOTICE.md).

## Cài nhanh
```sh
git clone <url-repo> && cd <tên-folder>
./setup.sh                 # tải DuckStation + SDL bridge, kiểm checksum, trỏ config vào bios/ và games/
# cài app tay cầm từ https://github.com/Peterksharma/switch2mac/releases vào /Applications
# bỏ game dump (.cue + .bin hoặc .chd) vào games/
./Choi-PS1.command
```
Thử trên macOS 27.2 với Chocobo Racing: game boot được với OpenBIOS, DuckStation nhận cả Pro Controller 2 và cặp Joy-Con 2. Chưa test đầy đủ nút, rung và save game.

---

## Trong folder này
- `DuckStation.app`: giả lập, `setup.sh` tải bản mới nhất từ GitHub `stenzek/duckstation` (kiểm checksum). Bản đã thử: `0.1-12870-g2c79bd36a`
- `bios/`: đang dùng `openbios.bin` (OpenBIOS, mã nguồn mở, build CI của PCSX-Redux ngày 04/12/2026). Nếu game lỗi, thay bằng BIOS dump từ máy PS1 của bạn
- `games/`: bỏ game dump từ đĩa vào đây (`.cue` + `.bin` để chung, hoặc `.chd`)

App kết nối tay cầm nằm ở `/Applications/Finally the Controller Works.app` (switch2mac v0.2.0, bản beta).

> **Trạng thái:** qua SDL bridge, DuckStation đã nhận Pro Controller 2 (`SDL-0`) và cặp Joy-Con 2 (`SDL-1`). Chưa test nút trong game, rung, và USB-C.

`sdl/libSDL3.0.dylib`: SDL 3.4.14 do tác giả switch2mac sửa (tag `v0.2.0`, ký ad-hoc, không notarize), `setup.sh` tải và kiểm SHA-256. `Choi-PS1.command` nạp nó vào DuckStation.

## Lần chạy đầu
1. Mở bằng cách double-click `Choi-PS1.command` (không mở thẳng `DuckStation.app`). Nếu Setup Wizard hiện ra thì làm theo. Đường dẫn `bios/` và `games/` đã được đặt sẵn.
2. Nếu macOS hỏi quyền truy cập folder Desktop, chọn **Allow**.

## Kết nối tay cầm (Bluetooth)
1. Mở **Finally the Controller Works** (icon tay cầm trên menu bar). Cho phép quyền **Bluetooth**.
2. Giữ nút **Sync** trên tay cầm đến khi đèn LED chạy. Những lần sau chỉ cần bấm một nút bất kỳ.
3. Theo README của app, Joy-Con 2 dùng được từng chiếc hoặc ghép cặp.
4. Kiểm tra nút và cần analog trong dashboard của app.

## Map nút trong DuckStation
1. Kết nối tay cầm trong app, rồi mở DuckStation bằng `Choi-PS1.command`. Mở thẳng `DuckStation.app` thì **không thấy tay cầm**.
2. **Settings → Controllers → Controller Port 1 → Automatic Mapping → SDL-0** (Pro Controller 2).
3. Người chơi 2: **Controller Port 2**, đổi type thành **Analog Controller**, rồi **Automatic Mapping → SDL-1** (Joy-Con 2 Pair).
4. Ghép cặp Joy-Con: trong Dashboard, mở rộng thẻ Joy-Con 2 (L) và bấm **Link**.

Bàn phím (mặc định): mũi tên = D-pad, `WASD` = cần trái, `I J K L` = △ □ ✕ ○, `Enter` = Start, `Backspace` = Select.

## Lưu ý
- OpenBIOS: chưa test việc save game. Hãy thử save trong game sớm, và dùng thêm save state (`F2` lưu, `F1` tải).
- Tay cầm ảo của app bị macOS 27 từ chối tạo, nên phải dùng SDL bridge.
- Nếu DuckStation update rồi tay cầm mất hoặc app không mở được, mở thẳng `DuckStation.app` (SDL gốc) và kiểm tra lại bridge.
- Cắm dây USB-C: chưa test. SDL trong DuckStation cần thư viện `libusb`, mà app không kèm theo và máy chưa cài qua Homebrew, nên nhiều khả năng chưa nhận.
- DuckStation chỉ ký ad-hoc, không được Apple notarize.
- Config: `~/Library/Application Support/DuckStation/settings.ini`.

## License
MIT cho script và tài liệu trong repo này ([LICENSE](LICENSE)). DuckStation, switch2mac và OpenBIOS do `setup.sh` tải hoặc kèm theo có license riêng của từng project; `bios/openbios.bin` theo [bios/OPENBIOS-NOTICE.md](bios/OPENBIOS-NOTICE.md).
