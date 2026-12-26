# Bộ vi xử lý ARM 32 bit đơn chu kỳ trên ZedBoard

**ELT3290 · Thiết kế số và vi xử lý**<br>
Trường Đại học Công nghệ, Đại học Quốc gia Hà Nội<br>
**Giảng viên hướng dẫn** · TS. Nguyễn Kiêm Hùng và Nguyễn Ngọc Quang

| Thành viên | MSSV | Nhiệm vụ | Tỷ lệ |
|---|---|---|---:|
| Nguyễn Trung Minh Tuấn | 24022925 | Thiết kế đường dữ liệu, ALU, tập thanh ghi và bộ nhớ. Tích hợp hệ thống và triển khai trên ZedBoard. | 50% |
| Tường Thanh Tú | 24022921 | Thiết kế bộ điều khiển, giải mã lệnh và xử lý cờ trạng thái. Viết chương trình hợp ngữ, testbench và chạy mô phỏng. | 50% |

[Mã nguồn trên GitHub](https://github.com/tuan1111nc/ARM32-Single-Cycle) · [Báo cáo PDF](report/24022925%20Nguy%E1%BB%85n%20Trung%20Minh%20Tu%E1%BA%A5n%2024022921%20T%C6%B0%E1%BB%9Dng%20Thanh%20T%C3%BA.pdf) · [Sơ đồ CPU](docs/rtl_cpu.pdf) · [Dạng sóng mô phỏng](report/waveform/) · [Video chạy từng lệnh](report/minhchung/video.mp4)

Lõi CPU 32 bit thực thi một tập con của ARM A32 trên phần logic khả trình của Zynq XC7Z020. Thiết kế dùng VHDL và chạy ở **25 MHz**. Chương trình mẫu gồm 25 từ lệnh, duyệt dãy `3, 7, 2, 8, 5, 4, 6, 1` để tính tổng và đếm số phần tử lẻ, chẵn.

**Chương trình mẫu** cho tổng **36**, **4 số lẻ** và **4 số chẵn**. CPU đọc lại tổng từ RAM rồi đặt bit 7 để tạo mã kết thúc `0x24 OR 0x80 = 0xA4`. Với tất cả công tắc ở mức 0, ba đèn LD7, LD5 và LD2 sáng khi chương trình hoàn tất.

## 1. Chạy mô phỏng trong Vivado

Tải dự án bằng **Code → Download ZIP** rồi giải nén, hoặc chạy lệnh sau.

```powershell
git clone https://github.com/tuan1111nc/ARM32-Single-Cycle.git
```

Mở thư mục chứa `README.md` và `project/`. Dự án đã có sẵn [ảnh ROM](rtl/rom_image.vhd) của chương trình mẫu. Chỉ cần Python khi muốn dịch lại hợp ngữ.

1. Dùng **Vivado 2022.2** có hỗ trợ Zynq-7000. Trên Windows, đặt toàn bộ dự án trong thư mục có đường dẫn ngắn, không dấu và có quyền ghi. Giữ nguyên vị trí tương đối giữa các thư mục.
2. Mở [project/arm32.xpr](project/arm32.xpr). Kiểm tra mô-đun tổng hợp là `zed_top`, mô-đun mô phỏng là `top_tb` và mã linh kiện là `xc7z020clg484-1`.
3. Chọn **Run Simulation → Run Behavioral Simulation**. Dự án mặc định chạy 4 µs. Trong **Tcl Console**, tìm bốn dòng `STORE` theo thứ tự dưới đây và thông báo `PASS top_tb`.

| Thời điểm | Địa chỉ byte (thập phân) | Dữ liệu (thập phân) | Dữ liệu (hex) | Ý nghĩa |
|---:|---:|---:|---:|---|
| 2.700 ns | 64 | 36 | `0x24` | Tổng |
| 2.740 ns | 68 | 4 | `0x04` | Số phần tử lẻ |
| 2.780 ns | 72 | 4 | `0x04` | Số phần tử chẵn |
| 2.980 ns | 76 | 164 | `0xA4` | Mã kết thúc |

Các mốc trên thuộc [kịch bản top_tb](tb/top_tb.vhd), trong đó testbench chủ động tạm dừng CPU một chu kỳ tại `PC = 0x3C`. Lần tạm dừng này kiểm tra rằng RAM chỉ ghi tổng một lần. Không có lần ghi nào vào địa chỉ byte 60 (`0x3C`). Kết quả đầy đủ nằm trong [nhật ký mô phỏng](evidence/top_tb.log).

<details>
<summary>Xem dạng sóng trong Vivado</summary>

Vivado lưu cách sắp xếp tín hiệu trong tệp `.wcfg` và dữ liệu mô phỏng trong `.wdb`.

- Để xem lần chạy mới, chọn phạm vi `top_tb` trong **Scope**, chọn các tín hiệu `clk`, `ce`, `pc`, `ins`, `we`, `y`, `wd` và `rd` trong **Objects**, rồi chọn **Add to Wave Window**. Chọn **Restart** và chạy lại 4 µs.
- Để xem dữ liệu đã lưu, mở [top_tb.wdb](evidence/top_tb.wdb) hoặc [post.wdb](evidence/post.wdb) trong Vivado. Các tệp [top_tb.vcd](evidence/top_tb.vcd) và [post.vcd](evidence/post.vcd) cũng có thể mở bằng trình đọc VCD.

</details>

## 2. Kiểm tra trên ZedBoard

### Nạp chương trình mẫu

Bản [zed_top_VADJ25.bit](evidence/zed_top_VADJ25.bit) dùng **VADJ = 2,5 V**. Kiểm tra cấu hình VADJ của bo trước khi nạp. Theo [ràng buộc chân](constraints/zed.xdc) và [báo cáo I/O](docs/io.rpt), tám công tắc và hai nút nhấn dùng LVCMOS25, còn chân xung nhịp và tám LED dùng LVCMOS33.

1. Kết nối bo qua cổng **JTAG PROG**. Trong Vivado, chọn **Open Hardware Manager → Open Target → Auto Connect**.
2. Chọn thiết bị `xc7z020`, mở **Program Device**, chọn tệp `zed_top_VADJ25.bit` trong thư mục `evidence/` rồi nhấn **Program**.
3. Kiểm tra đèn **DONE** và thông báo `End of startup status: HIGH`. Xem [ảnh nạp qua JTAG](report/minhchung/program.png).

### Chạy liên tục và đọc LED

Đưa cả tám công tắc về 0, nhấn rồi thả **BTNC** để reset. Giữ **SW7 = 0** và thay đổi SW6 đến SW0 theo bảng. Đọc LED theo thứ tự LD7 đến LD0, đèn sáng tương ứng với bit 1. Các mã SW và LED đều ở hệ mười sáu.

| SW | Công tắc bật | Tín hiệu đang xem | LED | Đèn sáng |
|---|---|---|---|---|
| [00](report/minhchung/00_0000-0000.jpg) | Không có | Dữ liệu lần ghi cuối | `A4` | LD7, LD5, LD2 |
| [10](report/minhchung/10_0001-0000.jpg) | SW4 | Địa chỉ lần ghi cuối | `4C` | LD6, LD3, LD2 |
| [20](report/minhchung/20_0010-0000.jpg) | SW5 | PC tại vòng lặp dừng | `60` | LD6, LD5 |
| [43](report/minhchung/43_0100-0011.jpg) | SW6, SW1, SW0 | R3, tổng | `24` | LD5, LD2 |
| [44](report/minhchung/44_0100-0100.jpg) | SW6, SW2 | R4, số phần tử lẻ | `04` | LD2 |
| [47](report/minhchung/47_0100-0111.jpg) | SW6, SW2, SW1, SW0 | R7, số phần tử chẵn | `04` | LD2 |

Mỗi mã SW trong bảng dẫn đến ảnh chụp tương ứng. LED chỉ hiển thị 8 bit thấp của tín hiệu được chọn.

### Chạy từng lệnh và kiểm tra nhánh BNE

Bật SW7 và SW5, tắt các công tắc còn lại (`SW = 0xA0`). Nhấn rồi thả **BTNC** để đưa PC về 0. Mỗi lần nhấn rồi thả **BTNU** cho CPU thực hiện một lệnh. Giữ nút không tạo thêm bước.

| Sau lần nhấn thứ 11 | Sau lần nhấn thứ 12 |
|:---:|:---:|
| ![LD5, LD3 và LD2 sáng khi PC bằng 0x2C](report/minhchung/pc0.png) | ![LD4 và LD2 sáng khi PC trở về 0x14](report/minhchung/pc1.png) |
| `PC = 0x2C` · Lệnh tiếp theo là `BNE loop` | `PC = 0x14` · Quay lại lệnh `LDR` |

Ở lượt đầu, `SUBS` giảm R2 từ 8 xuống 7 nên cờ Z bằng 0. Lệnh `BNE` nhảy về đầu vòng lặp theo phép tính `0x2C + 8 − 32 = 0x14`. Ở lượt cuối, R2 bằng 0 nên Z bằng 1 và CPU đi tiếp đến `0x30`. Lệnh `STRNE` tại đó cũng không ghi RAM vì điều kiện NE sai.

## 3. Thiết kế CPU

Lõi hỗ trợ bảy lệnh cơ sở của ARM A32. Khi CPU được phép chạy, mỗi lệnh hoàn tất trong một chu kỳ. Hai bộ nhớ lệnh và dữ liệu tách biệt, mỗi bộ nhớ chứa 64 từ 32 bit.

| Nhóm lệnh | Lệnh | Dạng toán hạng được hỗ trợ |
|---|---|---|
| Xử lý dữ liệu | `ADD`, `SUB`, `AND`, `ORR` | Thanh ghi không dịch bit hoặc hằng 8 bit không xoay |
| Truy cập bộ nhớ | `LDR`, `STR` | Địa chỉ cơ sở cộng độ dời 12 bit không âm, căn theo từ 4 byte |
| Rẽ nhánh | `B` | Độ dời có dấu 24 bit tính theo từ, lấy mốc `PC + 8` |

[Sơ đồ toàn hệ thống](docs/rtl_system.pdf) thể hiện cách [top.vhd](rtl/top.vhd) nối CPU với ROM và RAM. Trong [arm.vhd](rtl/arm.vhd), lõi CPU gồm hai khối chính.

- **Đường dữ liệu** — [datapath.vhd](rtl/datapath.vhd) nối [tập thanh ghi](rtl/regfile.vhd), [ALU](rtl/alu.vhd) và [khối mở rộng hằng](rtl/extend.vhd). Hai bộ cộng tính song song `PC + 4` và `PC + 8`. Khi đọc R15, CPU trả về `PC + 8`. [Xem sơ đồ Datapath](docs/rtl_datapath.pdf).
- **Bộ điều khiển** — [controller.vhd](rtl/controller.vhd) giải mã lệnh. Hàm `passes` trả về 1 khi các cờ NZCV đã lưu thỏa điều kiện Cond. Nếu điều kiện sai trong một chu kỳ thực thi, CPU tăng PC thêm 4 byte, giữ nguyên thanh ghi dữ liệu, cờ và RAM. [Xem sơ đồ Control Unit](docs/rtl_controller.pdf).

[zed_top.vhd](rtl/zed_top.vhd) chia xung 100 MHz xuống 25 MHz, đồng bộ tín hiệu từ công tắc và nút nhấn, lọc dội BTNU và chọn dữ liệu đưa ra LED. BTNC đặt lại PC, thanh ghi, cờ và dữ liệu hiển thị. RAM giữ nguyên nội dung qua reset.

## 4. Đổi chương trình và tạo bitstream mới

Chỉnh [asm/demo.s](asm/demo.s), mở PowerShell tại thư mục chứa README này rồi chạy bằng Python 3. Bộ dịch chỉ dùng thư viện chuẩn.

```powershell
python scripts/assemble.py
```

[assemble.py](scripts/assemble.py) là script duy nhất trong dự án. Lượt đầu xác định địa chỉ các nhãn. Lượt sau mã hóa tối đa 64 lệnh và tạo lại ba tệp.

| Tệp được ghi lại | Nội dung |
|---|---|
| [asm/memfile.dat](asm/memfile.dat) | Mỗi dòng chứa một từ lệnh 32 bit ở hệ mười sáu |
| [asm/listing.txt](asm/listing.txt) | Địa chỉ PC, mã máy và lệnh hợp ngữ tương ứng |
| [rtl/rom_image.vhd](rtl/rom_image.vhd) | Hằng `program` dùng để khởi tạo ROM khi mô phỏng và tổng hợp |

Vivado đọc lệnh từ `rom_image.vhd`. Nếu chỉ đổi dãy số đầu vào, chỉnh giá trị khởi tạo RAM trong [rtl/memory.vhd](rtl/memory.vhd). Dãy mẫu nằm ở các địa chỉ byte từ 4 đến 32, cách nhau 4 byte.

1. Cập nhật các giá trị dự kiến trong [testbench](tb/) nếu chương trình hoặc dữ liệu thay đổi. Chạy lại mô phỏng để kiểm tra.
2. Trong Vivado, chọn `zed_top` làm mô-đun tổng hợp. Chạy **Run Synthesis → Run Implementation → Generate Bitstream** và kiểm tra kết quả định thời.
3. Nạp **bitstream vừa tạo** qua JTAG. Tệp `zed_top_VADJ25.bit` trong [evidence/](evidence/) vẫn chứa chương trình mẫu.

## 5. Kiểm chứng và kết quả triển khai

### Sáu testbench chức năng

Trong **Simulation Sources**, nhấp chuột phải vào testbench cần chạy, chọn **Set as Top** rồi chạy mô phỏng hành vi. Với hai bài thử kéo dài 12 µs, nếu Vivado đã chạy 4 µs thì chạy thêm 8 µs. Kết thúc kiểm tra, chọn lại `top_tb` làm mặc định.

| Testbench | Thời gian | Nội dung kiểm tra | Nhật ký |
|---|---:|---|---|
| [unit_tb](tb/unit_tb.vhd) | 4 µs | ALU, cờ NZCV, mở rộng hằng, ghi PC và lệnh ngoài tập hỗ trợ | [PASS](evidence/unit_tb.log) |
| [conditions_tb](tb/conditions_tb.vhd) | 4 µs | 16 mã Cond × 16 tổ hợp NZCV đối với tín hiệu ghi RAM của STR | [PASS](evidence/conditions_tb.log) |
| [top_tb](tb/top_tb.vhd) | 4 µs | PC, thanh ghi, cờ, tạm dừng, bốn lần ghi và đọc lại tổng | [PASS](evidence/top_tb.log) |
| [step_tb](tb/step_tb.vhd) | 4 µs | Dội phím, nhấn giữ, nhả và nhấn lại BTNU | [PASS](evidence/step_tb.log) |
| [array_tb](tb/array_tb.vhd) | 12 µs | Ba dãy có 6, 0 và 8 số lẻ để phát hiện lỗi đảo hai bộ đếm | [PASS](evidence/array_tb.log) |
| [board_tb](tb/board_tb.v) | 12 µs | 12 lần đọc LED khi đổi SW và reset bo | [PASS](evidence/board_tb.log) |

### Tài nguyên và định thời

| Tài nguyên | Sau tổng hợp | Sau đi dây | Tỷ lệ sau đi dây |
|---|---:|---:|---:|
| LUT | 753 | 720 | 1,35% |
| Flip-flop | 442 | 442 | 0,42% |
| Chân I/O | 19 | 19 | 9,50% |
| BRAM | 0 | 0 | 0% |
| DSP | 0 | 0 | 0% |

Số liệu lấy từ [báo cáo tổng hợp](docs/util_synth.rpt) và [báo cáo sau đi dây](docs/util_route.rpt). Ở miền xung CPU 25 MHz, độ dư setup nhỏ nhất là **20,164 ns** và độ dư hold nhỏ nhất là **0,119 ns**. Xem [tổng hợp định thời](docs/timing.rpt) và [đường găng của CPU](docs/cpu_paths.rpt).

Sau triển khai, XSim chạy lại `board_tb` trong 12 µs với [netlist sau đi dây](evidence/zed_timesim.v) và [độ trễ SDF](evidence/zed.sdf). [Nhật ký gắn trễ](evidence/post_elab.log) xác nhận SDF được áp dụng thành công. [Kết quả mô phỏng định thời](evidence/post.log) khớp cả **12/12** lần lấy mẫu LED.

[Báo cáo DRC](docs/drc.rpt) ghi nhận cảnh báo `ZPS7-1` do thiết kế chỉ sử dụng phần logic khả trình, không tích hợp PS7. Nhóm đã kiểm tra trên bo bằng cách nạp qua JTAG. Khả năng tự khởi động từ bộ nhớ ngoài sau khi cấp lại nguồn chưa được kiểm chứng.
