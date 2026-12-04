# Lộ trình hoàn thiện `./shell` thành Desktop Environment (X11 + i3)

Tài liệu này tổng hợp những thành phần đã có và những mảnh ghép cần bổ sung để biến setup **i3 + X11** hiện tại thành một môi trường làm việc đầy đủ như Desktop Environment (DE), tối ưu cho laptop hybrid Intel + NVIDIA trên CachyOS/Arch Linux và quản lý gọn qua `stow`.

---

## 1. Hiện trạng đã có

### Trong repo `./shell` và `./keyd`
- **Window Manager**: `i3` (`4.25.1`) chia module trong `shell/.config/i3/conf.d/` (variables, `JetBrainsMono Nerd Font`, `workspace_layout tabbed`, gaps `inner 8 / outer 4`, keymap `sdfg`, workspace `1-5` + `Ctrl+1-5`, scratchpad, session mode).
- **Status bar**: `i3status` (`shell/.config/i3status/config`) có hiển thị âm lượng (`device = "default"` qua PipeWire-ALSA).
- **Hiển thị & Scale X11**: đồng bộ `120 DPI (1.25x)` qua `.Xresources`, `.xprofile`, `gtk-3.0/4.0`, `chrome-flags.conf`, Qt6 (`QT_FONT_DPI=120`). Xem thêm [x11-scaling.md](x11-scaling.md).
- **Bộ gõ & Remap phím**: `fcitx5` + `keyd` (`keyd/etc/keyd/default.conf`: swap `Left Alt` / `Left Super`, `CapsLock` tap=`Esc` / hold=`Ctrl`).
- **Âm thanh**: PipeWire + WirePlumber (`wpctl` trong `30-keybindings.conf`), có sẵn `pavucontrol`.

### Khoảng trống phát hiện trên máy (đã kiểm tra thực tế)
- Trong `20-autostart.conf` đang gọi **`dex`**, **`xss-lock`**, **`nm-applet`**, nhưng cả 3 gói này **hiện chưa được cài** trên hệ thống (chỉ mới có `i3lock`).
- Các dịch vụ nền đặc trưng của DE chưa có: **Polkit GUI agent**, **Keyring**, **Notification daemon**, **Compositor**, **Clipboard manager**, **Screenshot**, **USB automounter**, **Bluetooth applet**, **Launcher hiện đại**, **Wallpaper**, **File manager**, **Multi-monitor profile**.
- Gói **`brightnessctl`** đã được cài sẵn nhưng chưa gắn phím tắt `XF86MonBrightnessUp/Down` trong `i3`.

---

## 2. Những thành phần cần bổ sung (theo mức ưu tiên)

### Nhóm 1: Nền tảng bắt buộc để vận hành như DE

| Chức năng | Gói đề xuất (Arch/CachyOS) | Vai trò & Lưu ý |
| --- | --- | --- |
| **Polkit Authentication Agent** | `polkit-gnome` (hoặc `lxsession`) | Hiện hộp thoại nhập mật khẩu khi ứng dụng GUI cần quyền `root` (cài phần mềm, mount phân vùng, chỉnh hệ thống). Chạy `/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1`. |
| **Secret Service / Keyring** | `gnome-keyring` `libsecret` | Cung cấp `org.freedesktop.secrets` cho Chrome, Firefox, Git credential, Zed, Wi-Fi (`nm-applet`) lưu token/mật khẩu an toàn. Khởi chạy bằng `eval $(gnome-keyring-daemon --start)` và export `SSH_AUTH_SOCK` trong `.xprofile` (hoặc PAM). |
| **Notification Daemon** | `dunst` `libnotify` | Hiển thị thông báo desktop (app web, chat, cảnh báo pin yếu, trạng thái USB, screenshot...). Cấu hình tại `shell/.config/dunst/dunstrc` (nhớ đồng bộ font `JetBrainsMono Nerd Font` và DPI). |
| **Auto-lock & Idle Power** | `xss-lock` *(đã có `i3lock`)* | Bắt sự kiện suspend/gập nắp laptop và timeout X11 (`xset s` / `xset dpms`) để tự khóa màn hình qua `i3lock`. Có thể thay `i3lock` bằng `i3lock-color` hoặc `betterlockscreen` nếu muốn giao diện lock đẹp hơn. |
| **XDG Autostart** | `dex` | Để dòng `dex --autostart --environment i3` trong `20-autostart.conf` hoạt động đúng chuẩn `.desktop` autostart (hoặc bỏ `dex` nếu muốn quản lý 100% daemon thủ công trong `20-autostart.conf`). |
| **Clipboard Manager** | `xclip` `greenclip` *(hoặc `copyq`)* | Trên X11, đóng cửa sổ sẽ làm mất dữ liệu vừa copy. Cần clipboard daemon giữ lịch sử copy (cả text/ảnh) và gọi nhanh qua phím tắt (ví dụ `$mod+Shift+v` với `rofi`/`greenclip` hoặc `copyq`). |
| **Screenshot** | `flameshot` *(hoặc `maim` + `xclip`)* | Chụp vùng chọn, vẽ chú thích nhanh và copy thẳng vào clipboard (`Print`, `Shift+Print`). Lưu ý: nếu dùng `flameshot` trên màn `120 DPI`, kiểm tra scale hoặc dùng `QT_FONT_DPI=120`. |
| **Độ sáng màn hình** | *(đã có `brightnessctl`)* | Chỉ cần bổ sung phím tắt `XF86MonBrightnessUp/Down` vào `30-keybindings.conf`. |
| **Mạng & Bluetooth Tray** | `network-manager-applet` `blueman` | `nm-applet` để chọn Wi-Fi/VPN nhanh trên `i3bar` tray; `blueman-applet` để ghép nối tai nghe/chuột Bluetooth (hệ thống đã có `bluez`). |
| **Automount USB / Ổ ngoài** | `udiskie` | Tự động mount USB/ổ cứng gắn ngoài và cho phép eject an toàn từ system tray (`udiskie --tray`). |

---

### Nhóm 2: Trải nghiệm thị giác, Launcher & Tiện ích hằng ngày

| Chức năng | Gói đề xuất | Vai trò & Lưu ý |
| --- | --- | --- |
| **Compositor (Chống xé hình)** | `picom` | X11 + i3 không tự composite nên dễ bị tearing khi cuộn trình duyệt/xem video. `picom` bật VSync (`vsync = true`), hỗ trợ đổ bóng, làm mờ/bo góc nhẹ và trong suốt cho terminal. Cấu hình tại `shell/.config/picom/picom.conf`. |
| **Application Launcher** | `rofi` | Thay thế `dmenu` bằng launcher tìm ứng dụng `.desktop` (`rofi -show drun`), chuyển nhanh cửa sổ (`-show window`), menu nguồn, lịch sử clipboard; hỗ trợ icon, Unicode và `Xft.dpi` tốt hơn `dmenu`. |
| **Hình nền (Wallpaper)** | `feh` *(hoặc `nitrogen`)* | Đặt hình nền khi vào phiên (`exec_always --no-startup-id feh --bg-fill ...`), nếu kết hợp `picom` sẽ giúp desktop nhìn hoàn chỉnh hơn. |
| **File Manager & VFS** | `thunar` `gvfs` `tumbler` `file-roller` | Quản lý file GUI nhẹ, hỗ trợ trash, sftp/mtp, thumbnail ảnh/video và giải nén trực tiếp (phù hợp với GTK3 đã cấu hình DPI). Có thể kết hợp `yazi` cho terminal. |
| **Theme GTK, Icon & Con trỏ** | `lxappearance` `papirus-icon-theme` | Hiện `gtk-3.0/settings.ini` mới chỉnh DPI. Cần đồng bộ thêm theme tối (`Adwaita-dark` hoặc theme tùy chọn), icon theme, và `Xcursor.size` (ví dụ `24` hoặc `32` trong `.Xresources`) để con trỏ chuột không bị nhỏ/lệch kích thước giữa các app. |
| **Media Keys** | `playerctl` | Điều khiển Play/Pause/Next/Prev (`XF86AudioPlay`, `XF86AudioNext`, `XF86AudioPrev`) cho Chrome, Spotify, VLC... |

---

### Nhóm 3: Tối ưu riêng cho Laptop & Hoàn thiện Dotfiles

| Chức năng | Gói đề xuất | Vai trò & Lưu ý |
| --- | --- | --- |
| **Đa màn hình tự động** | `arandr` `autorandr` | Thiết lập bố cục khi cắm màn hình ngoài/máy chiếu qua `arandr`, lưu profile bằng `autorandr` để tự đổi độ phân giải/tỉ lệ khi cắm/rút cáp. |
| **Giảm ánh sáng xanh** | `redshift` | Tự hạ nhiệt độ màu vào ban đêm (chạy trên `modesetting` Intel `eDP-1` hoạt động bình thường). |
| **Power & DPMS** | `xorg-xset` *(hoặc `xfce4-power-manager`)* | Thiết lập thời gian tắt màn hình khi không dùng (`xset s 300`, `xset dpms 300 600 900`). |
| **Low-battery alert** | Script nhỏ + `dunstify`/`notify-send` | Cảnh báo khi pin dưới 15–20% (vì i3 không tự popup thông báo pin yếu như GNOME/KDE). |
| **Config app trong `./shell`** | — | Đưa thêm cấu hình của `alacritty` (`shell/.config/alacritty/alacritty.toml` với `JetBrainsMono Nerd Font`), `zed` (`shell/.config/zed/settings.json`), `bashrc` vào `./shell` để đồng bộ toàn bộ môi trường khi cài lại máy. |

---

## 3. Lệnh cài đặt tham khảo (CachyOS / Arch)

Bạn có thể cài gọn theo từng nhóm, ví dụ bộ lõi khuyến nghị:

```sh
sudo pacman -S --needed \
  polkit-gnome gnome-keyring libsecret \
  dunst libnotify xss-lock dex \
  picom rofi feh \
  flameshot xclip greenclip \
  network-manager-applet blueman udiskie \
  playerctl xorg-xset \
  thunar gvfs tumbler \
  arandr autorandr redshift \
  lxappearance papirus-icon-theme
```

*(Nếu dùng `rofi` + `greenclip` trên AUR/repo tùy kho, có thể thay `greenclip` bằng `copyq` hoặc `clipmenu` nếu kho mặc định chỉ có sẵn `copyq`.)*

---

## 4. Cấu trúc `./shell` đề xuất khi hoàn chỉnh

```text
shell/
├── .Xresources                      # Xft.dpi, Xcursor.theme, Xcursor.size
├── .xprofile                        # IME (fcitx5), xrdb, Qt DPI, gnome-keyring
└── .config/
    ├── alacritty/alacritty.toml     # Font JetBrainsMono Nerd Font, padding, opacity
    ├── chrome-flags.conf            # Scale X11 cho Chrome
    ├── dunst/dunstrc                # Style & vị trí notification
    ├── gtk-3.0/settings.ini         # DPI, GTK theme, icon theme, cursor
    ├── gtk-4.0/settings.ini         # DPI
    ├── i3/
    │   ├── config
    │   └── conf.d/
    │       ├── 00-variables.conf
    │       ├── 10-general.conf
    │       ├── 20-autostart.conf    # xrdb, fcitx5, picom, dunst, polkit, xss-lock, nm-applet, udiskie, blueman, feh
    │       ├── 30-keybindings.conf  # + brightnessctl, playerctl, flameshot, rofi, clipboard, lock
    │       ├── 40-workspaces.conf
    │       ├── 50-modes.conf
    │       └── 60-bar.conf
    ├── i3status/config              # (hoặc nâng cấp lên polybar nếu muốn bar tùy biến sâu)
    ├── picom/picom.conf             # VSync, shadow, fading, corner-radius
    └── rofi/config.rasi             # Theme & DPI cho launcher
```

### Mẫu bổ sung nhanh vào `20-autostart.conf` và `30-keybindings.conf` (sau khi cài gói)

Trong `20-autostart.conf`:
```i3config
exec --no-startup-id /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1
exec --no-startup-id picom -b
exec --no-startup-id dunst
exec --no-startup-id udiskie --tray
exec --no-startup-id blueman-applet
exec --no-startup-id xset s 300 300
exec --no-startup-id xset +dpms
exec --no-startup-id xset dpms 300 600 900
exec_always --no-startup-id feh --bg-fill ~/Pictures/wallpaper.jpg
```

Trong `30-keybindings.conf`:
```i3config
# Độ sáng màn hình (brightnessctl đã có sẵn)
bindsym XF86MonBrightnessUp exec --no-startup-id brightnessctl set 5%+
bindsym XF86MonBrightnessDown exec --no-startup-id brightnessctl set 5%-

# Media keys
bindsym XF86AudioPlay exec --no-startup-id playerctl play-pause
bindsym XF86AudioNext exec --no-startup-id playerctl next
bindsym XF86AudioPrev exec --no-startup-id playerctl previous

# Chụp màn hình & Khóa màn hình
bindsym Print exec --no-startup-id flameshot gui
bindsym $mod+Shift+x exec --no-startup-id i3lock -c 1e1e2e
```
