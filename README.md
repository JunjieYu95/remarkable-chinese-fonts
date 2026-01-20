# reMarkable Chinese Font Installer

Simple tools to install Chinese fonts on your reMarkable tablet, enabling proper display of Chinese EPUB and PDF files.

## Features

- 🚀 One-click font installation
- 📡 Supports both USB and Wi-Fi connections
- 🔒 Secure configuration (passwords stored locally, never committed)
- 🔄 Easy font management (install, check, uninstall)

## Prerequisites

- reMarkable tablet (tested on reMarkable 2)
- macOS or Linux computer
- USB cable or Wi-Fi connection to the same network

### Optional (for password automation)

Install `sshpass` to avoid typing your password repeatedly:

```bash
# macOS
brew install hudochenkov/sshpass/sshpass

# Ubuntu/Debian
sudo apt-get install sshpass
```

## Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/JunjieYu95/remarkable-chinese-fonts.git
cd remarkable-chinese-fonts
```

### 2. Download a Chinese Font

Download **Noto Sans SC** (recommended) from [Google Fonts](https://fonts.google.com/noto/specimen/Noto+Sans+SC):

1. Click "Download family"
2. Extract the ZIP file
3. Copy `NotoSansSC-Regular.ttf` to the `fonts/` folder

### 3. Configure Your Device (Optional)

Run the configuration helper:

```bash
./configure.sh
```

Or manually create `config/config.sh`:

```bash
cp config/config.example config/config.sh
# Edit config/config.sh with your device IP and password
```

**Find your device settings:**
- **IP Address**: On reMarkable, go to Settings > About > Network
  - USB connection: `10.11.99.1` (default)
  - Wi-Fi: Your device's IP address
- **SSH Password**: Settings > About > SSH

### 4. Install the Font

```bash
./install.sh
```

### 5. Restart the Reading App

```bash
./restart.sh
```

That's it! Your Chinese fonts should now display correctly.

## Scripts

| Script | Description |
|--------|-------------|
| `install.sh` | Install Chinese font on your reMarkable |
| `check.sh` | Check installed fonts on the device |
| `uninstall.sh` | Remove installed Chinese fonts |
| `configure.sh` | Interactive configuration helper |
| `restart.sh` | Restart the reading app (xochitl) |

## Folder Structure

```
remarkable-chinese-fonts/
├── install.sh              # Main installation script
├── check.sh                # Check installed fonts
├── uninstall.sh            # Remove fonts
├── configure.sh            # Configuration helper
├── restart.sh              # Restart reading app
├── config/
│   ├── config.example      # Example configuration
│   └── config.sh           # Your config (gitignored)
└── fonts/
    └── *.ttf               # Your font files (gitignored)
```

## Recommended Fonts

| Font | Size | Description |
|------|------|-------------|
| [Noto Sans SC](https://fonts.google.com/noto/specimen/Noto+Sans+SC) | ~10 MB | Google's open-source font, excellent coverage |
| [Source Han Sans](https://github.com/adobe-fonts/source-han-sans) | ~15 MB | Adobe's open-source font |
| [WenQuanYi Micro Hei](http://wenq.org/) | ~8 MB | Lightweight option |

## Troubleshooting

### Connection Failed

1. **Check device is powered on**
2. **Verify IP address**:
   - USB: `10.11.99.1`
   - Wi-Fi: Check Settings > About > Network
3. **Enable SSH**: Settings > About > SSH

### Font Not Displaying

1. **Restart the reading app**: `./restart.sh`
2. **Reboot the device** if fonts still don't appear
3. **Check font installation**: `./check.sh`

### Permission Denied

Verify your SSH password is correct (Settings > About > SSH on your device).

### sshpass Not Found

Install sshpass or enter the password manually when prompted:

```bash
# macOS
brew install hudochenkov/sshpass/sshpass
```

## Manual Installation

If the scripts don't work, you can install manually:

```bash
# 1. Upload font file
scp fonts/NotoSansSC-Regular.ttf root@10.11.99.1:/tmp/

# 2. SSH into device
ssh root@10.11.99.1

# 3. Install font (run on device)
mkdir -p /usr/share/fonts/ttf
cp /tmp/NotoSansSC-Regular.ttf /usr/share/fonts/ttf/
chmod 644 /usr/share/fonts/ttf/NotoSansSC-Regular.ttf
fc-cache -fv
systemctl restart xochitl
```

## Notes

- **System updates** may remove manually installed fonts. Re-run the installer after updates.
- **Font files are large** (~10 MB), so they're gitignored. Download them separately.
- **Passwords are stored locally** in `config/config.sh`, which is gitignored for security.

## License

MIT License - feel free to use and modify.

Font licenses:
- Noto Sans: [SIL Open Font License](https://scripts.sil.org/OFL)
- Source Han Sans: [SIL Open Font License](https://scripts.sil.org/OFL)

## Contributing

Contributions welcome! Please feel free to submit issues or pull requests.
