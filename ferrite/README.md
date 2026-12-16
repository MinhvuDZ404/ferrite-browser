# Ferrite

Trình duyệt web desktop viết 100% bằng Rust, mục tiêu cạnh tranh trực tiếp với Chrome trên
4 trục: hiệu năng tối đa và RAM thấp hơn; WebGPU-native trên wgpu (Vulkan/Metal/DX12 trực tiếp);
bảo mật và riêng tư (sandbox seccomp/landlock, không telemetry mặc định); 100% Rust thuần —
không C-dependency.

Trạng thái: G0 — nền móng (khởi động 12/2026). Lộ trình 7 giai đoạn / 27 tháng (T0 = 12/2026).

## Kiến trúc crate (workspace 12 crate)

| Hạng mục | Crate |
|---|---|
| Phân tích HTML | ferrite-html (bọc html5ever) |
| DOM | ferrite-dom (arena + handle, tự viết) |
| Kiểu dáng CSS | ferrite-css (bọc stylo) |
| Layout flex/grid | ferrite-layout (nền taffy) |
| Layout block/inline/float | ferrite-flow (tự viết) |
| Chữ và shaping | ferrite-text (swash, rustybuzz, icu4x) |
| JavaScript | ferrite-js (fork boa; tầng JIT cranelift ở G4) |
| Mạng | ferrite-net (hyper, quinn, rustls, hickory-dns) |
| Lưu trữ | ferrite-storage (redb) |
| GPU và raster | ferrite-gpu (wgpu, vello) |
| IPC / sandbox | ferrite-ipc (ipc-channel, seccompiler, landlock) |
| Vỏ trình duyệt | ferrite-app (winit, iced, điều phối tiến trình) |

Luồng trang: parse (html5ever) > DOM (ferrite-dom) > style (stylo) > layout (taffy + ferrite-flow)
> display-list > raster tile (vello) > composite (wgpu).

## Lộ trình

- **G0** Nền móng: workspace Cargo, CI giả lập, hệ thống phiên tự động, repo.
- **G1** Engine lõi trang tĩnh: html5ever + stylo + taffy + swash + wgpu. Cổng: render đúng trang
  Wikipedia tĩnh (so pixel với trình duyệt tham chiếu).
- **G2** Trình bày đầy đủ: ferrite-flow (block/inline/float), navigation, tabs UI (iced). Cổng:
  20 trang tin tức chuẩn không lỗi dựng hình; WPT 60%.
- **G3** JavaScript: fork boa + binding WebIDL + events + storage redb + DevTools v0. Cổng:
  Speedometer 3 tối thiểu 40% mức Chrome cùng máy.
- **G4** Hiệu năng và kiến trúc: JIT cranelift, song song layout, renderer sandbox, tab discarding.
  Cổng: RAM mỗi tab thấp hơn Chrome tối thiểu 30%; MotionMark tối thiểu 80%.
- **G5** Mở rộng: WebGPU-native, WebGL2 dịch lên wgpu, service worker, extension v0, media rav1d.
- **G6** Production: updater, crash report tôn trọng riêng tư, đóng gói 3 nền tảng, beta công khai.

## Build và kiểm thử (trong sandbox phát triển)

```sh
./build.sh        # bootstrap toolchain nếu thiếu + cargo build/test/clippy (-D warnings)
```

- Toolchain Rust stable sống tại `../tools/` (rustup, không dùng apt); nếu thư mục này bị mất,
  `build.sh` tự cài lại từ rustup-init (~4 phút, cần mạng).
- Kiểm soát phụ thuộc: `cargo-deny.toml` cấm 7 crate wrapper C phổ biến (openssl/curl/libz/
  freetype/fontconfig/x11-dl) và cho phép 11 giấy phép tương thích; nguyên tắc: 100% Rust.
- Kế hoạch chi tiết: `PLAN.md` (bản rút gọn vận hành); trạng thái chạy: `STATE.md`; hàng đợi việc:
  `TASKS.md`; log phiên tự động: `logs/SESSION_LOG.md`.

## Giấy phép

Kép: MIT + Apache-2.0 (xem `LICENSE-MIT` và `LICENSE-APACHE`).
