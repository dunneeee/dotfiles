# Đồng bộ Scale trên X11 + i3 (Font/DPI Scale)

## 1. Hiện tượng

Trên phiên làm việc **X11 + i3** (đăng nhập qua `ly-dm`), các ứng dụng hiển thị ở các tỉ lệ thu phóng khác nhau:

- **Google Chrome, Firefox**: hiển thị ở mức **1x** (`96 DPI`).
- **Alacritty, Zed Editor**: hiển thị lớn hơn rõ rệt (cảm giác **~1.5x–2x** so với trình duyệt).

---

## 2. Kết quả kiểm tra hệ thống

Các thông số đo được trên máy tại thời điểm kiểm tra:

| Thành phần | Trạng thái quan sát được |
| --- | --- |
| Màn hình (`xrandr`) | `eDP-1` `1920x1080`, kích thước vật lý `344mm x 193mm` (~15.5", **DPI vật lý ≈ 141.8 DPI**, tức ~`1.48x` so với `96 DPI`) |
| Xorg (`~/.local/share/xorg/Xorg.1.log`) | `modeset(0): DPI set to (96, 96)`, `NVIDIA(G0): DPI set to (75, 75)` |
| `xrdb -query` / `~/.Xresources` | Trống (chưa đặt `Xft.dpi`) |
| Biến môi trường (`env`) | Không có `GDK_SCALE`, `GDK_DPI_SCALE`, `QT_SCALE_FACTOR`, `WINIT_X11_SCALE_FACTOR`, v.v. |
| GTK / GSettings (`org.gnome.desktop.interface`) | `scaling-factor = 0`, `text-scaling-factor = 1.0`; chưa có `~/.config/gtk-3.0/settings.ini` hay `~/.config/gtk-4.0/settings.ini` |
| Xsettings daemon | Không có (`xsettingsd` chưa được cài) |
| Cấu hình riêng của Alacritty / Zed | Chưa có `~/.config/alacritty/` và `~/.config/zed/settings.json` |

---

## 3. Nguyên nhân gốc rễ

1. **Chrome, Firefox và các ứng dụng GTK truyền thống**:
   Khi `xrdb` không có `Xft.dpi` và không có Xsettings daemon (`xsettingsd`, `gsd-xsettings`, ...), các ứng dụng này fallback về chuẩn mặc định của X11 là **`96 DPI` (scale = `1.0x`)**.
2. **Alacritty (`winit`) và Zed (`gpui`)**:
   Khi `Xft.dpi` trong `xrdb` bị bỏ trống, các engine hiện đại tự đọc kích thước vật lý từ RandR/EDID (`344mm x 193mm` → `~141.8 DPI`) rồi chia cho `96 DPI` (`≈ 1.48`). Tỉ lệ này bị làm tròn lên bậc nguyên (**`2x`**) hoặc áp dụng DPI cao hơn `96`, khiến chữ và giao diện của Alacritty/Zed lớn hơn hẳn so với trình duyệt.

---

## 4. Vì sao dùng Font/DPI Scale (`Xft.dpi`) thay vì Display Scale

- **Display / Fractional Scale** (`xrandr --scale` hoặc `GDK_SCALE=2` rồi thu nhỏ lại bằng `xrandr`):
  - Bắt GPU render ở độ phân giải ảo lớn hơn `1920x1080` rồi nén xuống.
  - Làm tăng tải GPU/VRAM (đặc biệt trên hệ thống hybrid Intel + NVIDIA), tăng tiêu thụ pin và khiến chữ dễ bị mờ nhẹ do lọc ảnh.
- **Font / DPI Scale (`Xft.dpi` + `text-scaling-factor`)**:
  - Giữ nguyên khung hình native **`1920x1080` (1:1)** sắc nét tối đa và không phát sinh chi phí downscale.
  - Chỉ điều chỉnh kích thước font và các thành phần UI vector theo cùng một giá trị DPI.

---

## 5. Giải pháp đồng bộ đề xuất

### Bước 1: Chọn một mức DPI chuẩn duy nhất

- **`96` (`1.0x`)**: Kéo Alacritty & Zed về cùng kích thước gọn 1x như Chrome/Firefox hiện tại.
- **`120` (`1.25x`)**: Cỡ chữ vừa mắt hơn cho màn 15.5" `1920x1080`.
- **`144` (`1.5x`)**: Gần nhất với DPI vật lý của màn hình (~`141.8 DPI`).

### Bước 2: Đặt `Xft.dpi` trong `~/.Xresources` (nguồn chung cho X11)

Tạo `~/.Xresources` (có thể lưu tại `shell/.Xresources` để quản lý bằng `stow`):

```xresources
Xft.dpi: 120
```

Nạp vào X server khi khởi động phiên (trong `~/.xprofile` hoặc trong cấu hình autostart của `i3` như `~/.config/i3/conf.d/20-autostart.conf`):

```sh
xrdb -merge ~/.Xresources
```

> Sau khi `xrdb` có `Xft.dpi`, các thành phần như **i3 / i3bar**, **Alacritty (`winit`)**, **Zed**, **Firefox**, **Qt6** sẽ đọc chung một mốc DPI thay vì tự đoán từ RandR.

### Bước 3: Đồng bộ GTK / Chrome / Qt6

- **Nếu chọn `96 DPI` (1x)**:
  Chrome và Firefox vốn đã ở 1x nên không cần chỉnh thêm; Alacritty và Zed sẽ tự thu về 1x sau khi nạp `~/.Xresources` và khởi động lại ứng dụng.

- **Nếu chọn `120 DPI` (1.25x) hoặc `144 DPI` (1.5x)**:
  1. **GTK3 / GTK4 & Chrome (khuyên dùng `xsettingsd`)**:
     Trên i3 thuần không có Desktop Environment, cài thêm `xsettingsd` và tạo `~/.config/xsettingsd/xsettingsd.conf`:
     ```text
     Xft/DPI 122880
     ```
     *(Giá trị bằng `DPI * 1024`: `120 * 1024 = 122880`, `144 * 1024 = 147456`.)*
     Sau đó chạy nền trong `i3`:
     ```text
     exec --no-startup-id xsettingsd
     ```
  2. **Phương án thay thế nếu không cài `xsettingsd`**:
     - GTK: chạy `gsettings set org.gnome.desktop.interface text-scaling-factor 1.25` (hoặc `1.5`) và đặt `gtk-xft-dpi=122880` trong `~/.config/gtk-3.0/settings.ini`.
     - Google Chrome: thêm `--force-device-scale-factor=1.25` (hoặc `1.5`) vào `~/.config/chrome-flags.conf`.
  3. **Qt6** (trong `~/.xprofile`):
     ```sh
     export QT_AUTO_SCREEN_SCALE_FACTOR=1
     export QT_FONT_DPI=120
     ```

---

## 6. Lệnh kiểm tra nhanh

```sh
# Kiểm tra DPI đang nạp trong X11
xrdb -query

# Kiểm tra kích thước màn hình và EDID
xrandr --query | grep -E 'connected|primary'

# Kiểm tra text-scaling-factor của GTK/GSettings
gsettings get org.gnome.desktop.interface text-scaling-factor
```
