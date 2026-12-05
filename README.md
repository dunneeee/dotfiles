# Quiet Shell — Arch / CachyOS + X11 + i3 + Zsh Dotfiles

Bộ cấu hình môi trường làm việc gọn nhẹ trên **Arch / CachyOS (X11 + i3)**, đồng bộ DPI (`120 DPI` / `1.25x`), dark theme (**Catppuccin Mocha / Adwaita Dark**) xuyên suốt `i3`, `i3bar`, `i3status`, `dmenu`, `dunst`, `alacritty`, `i3lock-color` và `zsh`, bộ gõ **fcitx5**, remap phím **keyd**, quản lý idle/sleep + **Caffeine Mode**, và quản lý symlink bằng **GNU Stow**.

---

## 1. Cấu trúc thư mục

```text
.
├── shell/                          # Stow package cho người dùng (stow -t ~ shell)
│   ├── .Xresources                 # Xft.dpi=120, Xcursor Adwaita size 30
│   ├── .xprofile                   # fcitx5, xrdb, Qt DPI, GNOME Keyring
│   ├── .zshrc                      # Cấu hình Zsh + plugin + modern CLI
│   └── .config/
│       ├── autostart/              # .desktop khởi chạy qua dex (OnlyShowIn=i3)
│       ├── chrome-flags.conf       # Force scale 1.25x cho Google Chrome trên X11
│       ├── dunst/dunstrc           # Notification daemon (Catppuccin Mocha)
│       ├── gtk-3.0/settings.ini    # GTK3 DPI, dark theme, icon, cursor
│       ├── gtk-4.0/settings.ini    # GTK4 DPI, dark theme, icon, cursor
│       ├── i3/
│       │   ├── config              # Nạp các module trong conf.d/
│       │   ├── conf.d/             # 00-variables .. 60-bar (Catppuccin Mocha)
│       │   └── scripts/
│       │       ├── brightness.sh   # Chỉnh độ sáng màn hình/đèn phím + OSD
│       │       ├── volume.sh       # Chỉnh âm lượng loa/mic + OSD + i3bar
│       │       ├── lock.sh         # Màn hình khóa i3lock-color (Catppuccin Mocha)
│       │       ├── caffeine.sh     # Toggle Caffeine Mode + cập nhật i3bar & dunst
│       │       ├── idle-sleep.sh   # Tự suspend khi rảnh (Pin 15p / Sạc 30p)
│       │       └── screenshot.sh   # Chụp màn hình qua flameshot
│       ├── i3status/config         # Thanh trạng thái i3bar + PipeWire + Caffeine
│       ├── picom/picom.conf        # Compositor (glx, vsync, shadow, fading)
│       ├── starship.toml           # Prompt Starship (Catppuccin Mocha)
│       └── zsh/
│           ├── theme.zsh           # Màu fzf, bat, syntax/autosuggest, fallback prompt
│           └── git-alias.zsh       # Oh My Zsh Git aliases & helper functions
├── alacritty/                      # Stow package riêng cho Alacritty (stow -t ~ alacritty)
│   └── .config/alacritty/
│       └── alacritty.toml          # Catppuccin Mocha + JetBrainsMono Nerd Font
├── keyd/                           # Stow package toàn hệ thống (sudo stow -t / keyd)
│   └── etc/keyd/default.conf       # Swap Left Alt <-> Left Super, CapsLock=Esc/Ctrl
└── docs/                           # Tài liệu chi tiết quá trình triển khai
    ├── summary.md
    ├── x11-scaling.md
    └── de-workflow-roadmap.md
```

---

## 2. Cài đặt gói bằng `pacman`

> Tất cả gói bên dưới đều có sẵn trong kho chính thức của **Arch / CachyOS** (`extra` / `cachyos-extra-*`). Danh sách đã bao gồm cả các gói nền tảng (`psmisc`, `python`, `pipewire-pulse`, `adwaita-*`, `fcitx5-unikey`, ...) để cài mới hoàn toàn từ đầu không bị thiếu lệnh.

### 2.1. Nền tảng X11, `i3`, Font/Theme & Công cụ hệ thống

```sh
sudo pacman -S --needed \
  xorg-server xorg-xinit xorg-xrdb xorg-xrandr ly \
  i3-wm i3status i3lock-color dmenu alacritty \
  stow keyd psmisc python git neovim xdg-user-dirs \
  ttf-jetbrains-mono-nerd adwaita-icon-theme adwaita-cursors adwaita-fonts \
  noto-fonts noto-fonts-emoji
```

> Ghi chú vai trò một số gói dễ sót khi cài máy mới:
> - `psmisc`: cung cấp `killall` (dùng trong `volume.sh`, `caffeine.sh`, `00-variables.conf` để refresh `i3status` ngay lập tức).
> - `python`: dùng trong `screenshot.sh` để đọc tọa độ cửa sổ đang focus từ `i3-msg -t get_tree`.
> - `adwaita-icon-theme`, `adwaita-cursors`, `adwaita-fonts`: đồng bộ icon, con trỏ `Adwaita` (`30px`) và font `Adwaita Sans 11` cho GTK3/GTK4/Dunst/X11.

### 2.2. Desktop, Âm thanh (PipeWire), Bộ gõ (`fcitx5`), Idle Power & File Manager

```sh
sudo pacman -S --needed \
  picom dunst libnotify polkit-gnome gnome-keyring libsecret \
  dex feh flameshot xclip xss-lock xorg-xset xprintidle brightnessctl \
  networkmanager network-manager-applet bluez bluez-utils blueman \
  pipewire pipewire-audio pipewire-pulse pipewire-alsa wireplumber pavucontrol \
  fcitx5 fcitx5-unikey fcitx5-gtk fcitx5-qt fcitx5-configtool \
  thunar gvfs tumbler
```

> Ghi chú:
> - `pipewire-pulse`: cung cấp `pactl` / tương thích PulseAudio để `idle-sleep.sh` nhận biết khi đang phát âm thanh và bỏ qua auto-sleep.
> - `fcitx5-unikey`, `fcitx5-gtk`, `fcitx5-qt`, `fcitx5-configtool`: bộ gõ tiếng Việt và hỗ trợ nhập liệu trên app GTK/Qt/Electron.

### 2.3. Zsh & Modern CLI Stack

```sh
sudo pacman -S --needed \
  zsh starship eza bat zoxide fzf fd ripgrep yazi \
  zsh-autosuggestions zsh-history-substring-search \
  zsh-syntax-highlighting zsh-completions
```

### 2.4. Cài nhanh tất cả trong 1 lệnh

```sh
sudo pacman -S --needed \
  xorg-server xorg-xinit xorg-xrdb xorg-xrandr ly \
  i3-wm i3status i3lock-color dmenu alacritty \
  stow keyd psmisc python git neovim xdg-user-dirs \
  ttf-jetbrains-mono-nerd adwaita-icon-theme adwaita-cursors adwaita-fonts \
  noto-fonts noto-fonts-emoji \
  picom dunst libnotify polkit-gnome gnome-keyring libsecret \
  dex feh flameshot xclip xss-lock xorg-xset xprintidle brightnessctl \
  networkmanager network-manager-applet bluez bluez-utils blueman \
  pipewire pipewire-audio pipewire-pulse pipewire-alsa wireplumber pavucontrol \
  fcitx5 fcitx5-unikey fcitx5-gtk fcitx5-qt fcitx5-configtool \
  thunar gvfs tumbler \
  zsh starship eza bat zoxide fzf fd ripgrep yazi \
  zsh-autosuggestions zsh-history-substring-search zsh-syntax-highlighting zsh-completions
```

---

## 3. Triển khai cấu hình (`stow` & dịch vụ)

### 3.1. Clone / di chuyển vào repo

```sh
cd ~/Projects/shell
```

### 3.2. Liên kết dotfiles người dùng (`shell/` & `alacritty/`)

Kiểm tra trước bằng dry-run để đảm bảo không xung đột với file có sẵn trong `~/`:

```sh
stow -n -v -t ~ shell alacritty
```

> Nếu `~/.zshrc` hoặc `~/.config/i3` đang là file thật từ trước, hãy sao lưu hoặc xóa bỏ trước khi stow (`mv ~/.zshrc ~/.zshrc.bak`).

Thực hiện tạo symlink:

```sh
stow -t ~ shell alacritty
```

### 3.3. Liên kết cấu hình bàn phím `keyd` (toàn hệ thống)

```sh
sudo stow -t / keyd
sudo systemctl enable --now keyd
```

Nếu chỉnh sửa `keyd/etc/keyd/default.conf` về sau, nạp lại ngay bằng:

```sh
sudo keyd reload
```

### 3.4. Đặt Zsh làm shell mặc định, khởi tạo thư mục & dịch vụ

```sh
# Đặt zsh làm shell đăng nhập (cần đăng xuất/đăng nhập lại để có hiệu lực)
chsh -s /usr/bin/zsh

# Khởi tạo các thư mục người dùng chuẩn (~/Pictures, ~/Downloads, ...) và thư mục hình nền cho feh
xdg-user-dirs-update
mkdir -p ~/Pictures/Wallpapers

# Bật các dịch vụ hệ thống (NetworkManager, Bluetooth, và Display Manager ly nếu cài mới)
sudo systemctl enable --now NetworkManager bluetooth
# sudo systemctl enable ly@tty2.service

# Bật socket PipeWire / WirePlumber cho user (thường đã tự bật sẵn khi cài gói)
systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service
```

---

## 4. Hướng dẫn sử dụng

### 4.1. Remap bàn phím (`keyd`)

| Phím vật lý | Hành vi |
| --- | --- |
| `Left Alt` ↔ `Left Super` | Hoán đổi hai phím cho nhau (`$mod` của `i3` nằm ở vị trí `Left Alt` vật lý) |
| `CapsLock` (nhấn nhả) | `Esc` |
| `CapsLock` (nhấn giữ) | `Control` |

---

### 4.2. Phím tắt `i3` (`$mod = Mod4`)

#### Ứng dụng & Hệ thống
| Phím tắt | Chức năng |
| --- | --- |
| `$mod + Return` hoặc `$mod + t` | Mở terminal (`i3-sensible-terminal`) |
| `$mod + w` | Mở launcher `dmenu_run` (Catppuccin Mocha) |
| `$mod + q` | Đóng cửa sổ đang focus (`kill`) |
| `$mod + Shift + i` | Bật/tắt **Caffeine Mode** (tạm dừng auto-lock, tắt màn hình & auto-sleep) |
| `$mod + Ctrl + r` | Reload cấu hình `i3` |
| `$mod + Shift + r` | Restart `i3` tại chỗ |
| `$mod + Shift + e` | Hộp thoại xác nhận thoát `i3` |

#### Focus & Di chuyển cửa sổ (`s d f g` + phím mũi tên)
| Phím tắt | Chức năng |
| --- | --- |
| `$mod + s / d / f / g` *(hoặc mũi tên)* | Chuyển focus Trái / Xuống / Lên / Phải |
| `$mod + Shift + s / d / f / g` *(hoặc mũi tên)* | Di chuyển cửa sổ Trái / Xuống / Lên / Phải |

#### Layout, Split & Floating
| Phím tắt | Chức năng |
| --- | --- |
| `$mod + v` | Bật/tắt chế độ cửa sổ nổi (`floating toggle`) |
| `$mod + \` | Chuyển container sang xếp dọc (`layout splitv`) |
| `$mod + -` | Chuyển container sang xếp ngang (`layout splith`) |
| `$mod + h` | Chia hướng ngang cho cửa sổ kế tiếp (`split h`) |
| `$mod + c` | Xoay vòng layout (`layout toggle all`) |
| `$mod + Shift + c` | Đưa về layout mặc định (`layout default`) |
| `$mod + grave` (`` ` ``) | Hiện/ẩn cửa sổ trong Scratchpad |
| `$mod + Shift + grave` (`` ` ``) | Đưa cửa sổ vào Scratchpad |

#### Workspace (`1` – `10`)
| Phím tắt | Chức năng |
| --- | --- |
| `$mod + 1..5` | Chuyển sang workspace `1..5` |
| `$mod + Ctrl + 1..5` | Chuyển sang workspace `6..10` |
| `$mod + Tab` | Chuyển qua lại giữa 2 workspace gần nhất (`workspace back_and_forth`) |
| `$mod + Shift + 1..5` | Chuyển cửa sổ sang workspace `1..5` (giữ focus hiện tại) |
| `$mod + Shift + Ctrl + 1..5` | Chuyển cửa sổ sang workspace `6..10` (giữ focus hiện tại) |

#### Chế độ đặc biệt (Modes)
| Phím tắt | Mode & Phím con |
| --- | --- |
| `$mod + r` | **Resize**: `j`/`k`/`l`/`;` hoặc phím mũi tên để chỉnh kích thước; `Enter`/`Esc`/`$mod+r` để thoát |
| `$mod + Escape` | **Session**: `l` (khóa màn hình), `p` (sleep / suspend), `s` (tắt máy), `r` (khởi động lại), `e` (đăng xuất `i3`) |
| `$mod + x` | **Screenshot** (`flameshot`): `f` (toàn màn hình), `w` (cửa sổ đang focus), `r` (chọn vùng) → copy clipboard; thêm `Shift` (`F`/`W`/`R`) để lưu vào `~/Pictures/Screenshoots` |

#### Auto-lock, Idle Sleep & Caffeine Mode
- **Mốc thời gian mặc định**: `5 phút` khóa màn hình (`xss-lock` + `lock.sh`), `6 phút` tắt màn hình (`xset dpms`), `15 phút` tự sleep khi dùng pin / `30 phút` khi cắm sạc (`idle-sleep.sh`, bỏ qua nếu đang phát âm thanh).
- **Caffeine Mode (`$mod + Shift + i`)**: tắt tạm X11 screensaver/DPMS, chặn `systemd-inhibit --what=idle`, tạm dừng `idle-sleep.sh`, hiển thị `󰅶 Caffeine` trên `i3bar` và gửi thông báo `dunst`. Đóng nắp laptop vẫn suspend và khóa bình thường để an toàn phần cứng.

#### Thông báo (`dunst`), Âm thanh (`wpctl`) & Độ sáng (`brightnessctl`)
| Phím tắt | Chức năng |
| --- | --- |
| `$mod + n` | Đóng thông báo hiện tại |
| `$mod + Shift + n` | Đóng toàn bộ thông báo |
| `$mod + Ctrl + n` | Mở lại thông báo vừa đóng |
| Phím Media (`XF86Audio*`) | Tăng/giảm âm lượng 5% (giới hạn 100%), tắt tiếng loa/mic, hiện thanh tiến trình qua `dunst` |
| Phím Độ sáng (`XF86MonBrightnessUp/Down`, `XF86KbdBrightnessUp/Down`) | Tăng/giảm độ sáng màn hình 5% (giữ tối thiểu 1%) & đèn bàn phím, hiện thanh tiến trình qua `dunst` |

---

### 4.3. Zsh & Modern CLI

- **Lệnh hiện đại** (tự kích hoạt nếu đã cài gói tương ứng):
  - `eza`: `ls`, `l`, `ll` (kèm git status), `la`, `lt` (tree 2 tầng), `tree`.
  - `bat`: `cat` (không phân trang, không khung), `catp` (đầy đủ), làm `MANPAGER` có highlight (`BAT_THEME="ansi"` ăn theo bảng màu Alacritty).
  - `zoxide`: `cd` ánh xạ sang `z`, `cdi` ánh xạ sang `zi` (chọn tương tác qua `fzf`).
  - `yazi`: gõ `y` để duyệt file, thoát ra sẽ tự `cd` vào thư mục đang đứng.
  - `fzf` + `fd`: `Ctrl+T` (tìm file có preview `bat`), `Alt+C` (nhảy thư mục có preview `eza`), `Ctrl+R` (tìm lịch sử lệnh).
- **Git aliases** ([git-alias.zsh](shell/.config/zsh/git-alias.zsh)): bộ alias chuẩn Oh My Zsh (`g`, `gst`, `gaa`, `gcmsg`, `gco`, `gsw`, `gp`, `gl`, `glog`, `gbcopy` copy tên branch hiện tại vào clipboard...).
- **Theme & Prompt**: `FZF_DEFAULT_OPTS`, `BAT_THEME`, màu `zsh-autosuggestions` & `zsh-syntax-highlighting` đặt trong [theme.zsh](shell/.config/zsh/theme.zsh); prompt [starship.toml](shell/.config/starship.toml) dùng bảng màu **Catppuccin Mocha** (tự chuyển sang fallback prompt nếu chưa cài `starship`).

---

## 5. Kiểm tra & Gỡ cài đặt

### Kiểm tra cấu hình

```sh
# Kiểm tra cú pháp i3
i3 -C -c ~/.config/i3/config

# Kiểm tra cú pháp Zsh
zsh -n ~/.zshrc ~/.config/zsh/theme.zsh ~/.config/zsh/git-alias.zsh

# Kiểm tra cấu hình Alacritty
alacritty migrate -d -s -c ~/.config/alacritty/alacritty.toml

# Kiểm tra trạng thái keyd
sudo systemctl status keyd
```

### Gỡ symlink (`unstow`)

```sh
cd ~/Projects/shell
stow -D -t ~ shell alacritty
sudo stow -D -t / keyd
```
