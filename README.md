# CasioWatch — Digital Watch & Calendar in SystemVerilog

Thiết kế đồng hồ số kèm lịch vạn niên (giờ, phút, giây, ngày, tháng, năm) viết bằng **SystemVerilog**, hướng tới kit FPGA có 8 LED 7 đoạn active-low (`HEX0`–`HEX7`) và xung nhịp hệ thống `50 MHz` (như Intel/Altera DE2 / DE2-115).

## Tính năng chính

- Đếm thời gian thực theo chuẩn 24 giờ (`00:00:00` – `23:59:59`).
- Lịch ngày / tháng / năm (`DD/MM/YYYY`) hỗ trợ đủ số ngày theo tháng (28, 29, 30, 31) và **quy tắc năm nhuận Gregorian** (chia hết cho 4, loại trừ năm tròn thế kỷ không chia hết cho 400).
- 8 chế độ hoạt động điều khiển bằng nút nhấn active-low (`KEY[0]`–`KEY[2]`):
  - Xem giờ:phút:giây hoặc nhấn giữ nút `incr` để xem ngày/tháng/năm.
  - Chỉnh từng trường riêng lẻ (giây, phút, giờ, ngày, tháng, 2 số cuối năm, 2 số đầu năm) với hiệu ứng nhấp nháy ở cặp LED đang chỉnh.
- Testbench tự kiểm tra (`PASS`/`FAIL`) bao phủ chạy đồng hồ, chỉnh thời gian, hiển thị ngày/tháng/năm, năm nhuận và nhảy thế kỷ.

## Cấu trúc dự án

| File | Mô tả |
| --- | --- |
| `casio_watch_top.sv` | Module top-level ghép nối bộ chia tần, các bộ đếm, bộ điều khiển và giải mã LED 7 đoạn |
| `frequency_divider.sv` | Bộ chia tần tạo xung enable `1 Hz` (1 giây) và `2 Hz` (0.5 giây) |
| `item_counter.sv` | Bộ đếm tham số hóa dùng chung cho giây, phút, giờ, ngày, tháng, năm |
| `day_per_month_cal.sv` | Tính số ngày tối đa trong tháng (có xét năm nhuận Gregorian) |
| `controller.sv` | Máy trạng thái điều khiển 8 chế độ, xung tăng giá trị và nhấp nháy LED |
| `bin_dec_convert.sv` | Chọn dữ liệu hiển thị (giờ/ngày) và tách số nhị phân `0–99` thành hàng chục & đơn vị |
| `display_7_seg.sv` | Giải mã BCD sang LED 7 đoạn (active-low, common anode) |
| `design_paramters.sv` | Định nghĩa tần số clock rút gọn phục vụ mô phỏng |
| `testbench.sv` | Testbench mô phỏng và tự động kiểm tra các kịch bản hoạt động |
| `sim.do` | Script biên dịch và chạy mô phỏng nhanh bằng ModelSim / QuestaSim |
| `docs/` | Ảnh dạng sóng kết quả mô phỏng (`*.png`) và log kiểm thử (`simulation_log.txt`) |

## Kết quả mô phỏng & dạng sóng

Toàn bộ thiết kế được biên dịch và kiểm chứng trên **ModelSim - Intel FPGA Edition 2020.1** (`Errors: 0, Warnings: 0`, **11/11 test cases PASS** — xem chi tiết tại [docs/simulation_log.txt](docs/simulation_log.txt)).

### Tổng quan dạng sóng trên ModelSim (toàn bộ chu kỳ 24 giờ ngày `29/02/2024`)
![ModelSim Waveform Overview](docs/modelsim_waveform_overview.png)

### 1. Chế độ chỉnh phút (`mode_cnt = 2`) và quay về chế độ đồng hồ
![Minute Adjustment Waveform](docs/waveform_adjust_mode.png)

### 2. Chuyển ngày tháng 2 năm nhuận (`28/02/2024 → 29/02/2024`, `day_max = 29`)
![Leap Year 2024 Waveform](docs/waveform_leap_year_2024.png)

### 3. Năm tròn thế kỷ không nhuận (`28/02/2100 → 01/03/2100`, `day_max = 28`)
![Non-Leap Year 2100 Waveform](docs/waveform_non_leap_2100.png)

### 4. Chuyển giao thế kỷ (`31/12/2099 23:59:59 → 01/01/2100 00:00:00`)
![Century Rollover Waveform](docs/waveform_century_rollover.png)

## Giao tiếp phần cứng (DE2 / DE2-115)

### Tín hiệu đầu vào (Active-Low cho nút nhấn)

| Cổng | Gợi ý chân kit | Chức năng |
| --- | --- | --- |
| `clk` | `CLOCK_50` | Xung nhịp hệ thống (`P_CLK_FREQ_SOURCE = 50000000`) |
| `rst_n` | `KEY[0]` | Reset đồng hồ về `00:00:00` ngày `01/01/0000` |
| `set` | `KEY[1]` | Nhấn giữ mỗi `1s` để chuyển vòng qua 8 chế độ (`0` → `7`) |
| `incr` | `KEY[2]` | Ở chế độ `0`: nhấn giữ để xem `DD MM YYYY`. Ở chế độ `1–7`: nhấn giữ để tăng giá trị (`2 Hz`) |

### Bố trí LED 7 đoạn (`HEX7` → `HEX0`)

| Chế độ | `HEX7`–`HEX6` | `HEX5`–`HEX4` | `HEX3`–`HEX2` | `HEX1`–`HEX0` |
| --- | --- | --- | --- | --- |
| `0` (Mặc định, `incr = 1`) | Giờ (`HH`) | Phút (`MM`) | Giây (`SS`) | Tắt |
| `0` (Xem lịch, `incr = 0`) | Ngày (`DD`) | Tháng (`MM`) | 2 số đầu năm (`YY`) | 2 số cuối năm (`YY`) |
| `1` – `3` (Chỉnh Giây/Phút/Giờ) | Giờ (nháy ở mode 3) | Phút (nháy ở mode 2) | Giây (nháy ở mode 1) | Tắt |
| `4` – `7` (Chỉnh Ngày/Tháng/Năm) | Ngày (nháy ở mode 4) | Tháng (nháy ở mode 5) | 2 số đầu năm (nháy ở mode 7) | 2 số cuối năm (nháy ở mode 6) |

## Hướng dẫn chạy mô phỏng

### Với ModelSim / QuestaSim (CLI)

```bash
vsim -c -do "do sim.do; quit -f"
```

### Với ModelSim GUI

Mở ModelSim, chuyển thư mục làm việc về thư mục gốc của project và chạy trong cửa sổ Transcript:

```tcl
do sim.do
```

Kết quả mong đợi: `===== ALL TESTS PASSED =====` với `Errors: 0, Warnings: 0`.
