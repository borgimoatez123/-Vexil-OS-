# Vexil OS

### A Minimal Desktop System Monitor for KDE Plasma 6

**Version:** 0.1.0-alpha  
**Platform:** Fedora Linux 45  
**Desktop Environment:** KDE Plasma 6.8.4 (Wayland)  
**Status:** Early Development  
**License:** To be determined

---

## Overview

**Vexil OS** is a customized KDE Plasma desktop experience focused on minimalism, system visibility, and a clean visual identity.

The project introduces a custom desktop system-monitor widget that displays real-time hardware and operating-system information through a compact, transparent interface.

Instead of relying on multiple monitoring applications, Vexil integrates essential system information directly into the desktop.

The current version is developed and tested on Fedora Linux with KDE Plasma 6.

## Features

### System Information
- Linux kernel version
- Vexil OS branding
- System uptime

### Memory Monitoring
- Total RAM
- Used RAM
- Free RAM
- Memory usage percentage
- Buffers
- Cache
- Swap usage

### zRAM Monitoring
- Compressed memory data
- Compressed memory size
- Active compression algorithm

### CPU Monitoring
- CPU identification
- Total CPU utilization
- Per-core utilization
- Individual CPU usage bars

### Network Monitoring
- Active network interface
- Local IP address
- Download speed
- Upload speed

### Disk Monitoring
- Root filesystem usage
- Home filesystem usage
- Used storage
- Total storage
- Usage percentage

### Interface
- Custom Vexil OS branding
- Dark transparent-style interface
- Compact system-monitor layout
- Live data updates
- KDE Plasma desktop integration

---

## Architecture

Vexil uses two main components:

```text
             VEXIL OS
                 |
        KDE Plasma 6 Widget
                 |
             main.qml
                 |
        Plasma5Support
         DataSource API
                 |
         Executable Engine
                 |
          monitor.py
                 |
       Linux System Interfaces
                 |
       JSON System Information
                 |
          QML Dashboard
```

### 1. Frontend: QML

The desktop widget is implemented using Qt Quick and QML.

Main responsibilities:
- Render the user interface.
- Display system information.
- Format memory and storage values.
- Render CPU usage bars.
- Update the interface when new monitoring data arrives.

Main file:

`contents/ui/main.qml`

### 2. Backend: Python

The monitoring script collects system information and outputs it as JSON.

Main file:

`scripts/monitor.py`

The monitoring script provides information about:

- CPU utilization
- Memory statistics
- zRAM
- Network traffic
- Disk usage
- Kernel version
- System uptime

### 3. Communication

The current implementation uses the KDE Plasma5Support compatibility API:

- `Plasma5Support.DataSource`
- `executable` Data Engine
- `newData` signal
- JSON parsing in QML

The widget requests updated monitoring information periodically and uses the returned JSON to refresh the interface.

---

## Project Structure

```text
vexil/
│
├── .gitignore
│
├── metadata.json
│
├── contents/
│   └── ui/
│       └── main.qml
│
├── scripts/
│   ├── monitor.py
│   └── test-source.sh
│
└── README.md
```

### File Responsibilities

| File | Description |
|---|---|
| `metadata.json` | Plasma widget metadata |
| `main.qml` | Widget interface and data integration |
| `monitor.py` | System monitoring and JSON output |
| `test-source.sh` | Executable Engine testing script |
| `.gitignore` | Git ignored files |

---

## Requirements

The current development environment:

| Component | Version |
|---|---|
| Operating System | Fedora Linux 45 |
| Desktop Environment | KDE Plasma 6.8.4 |
| Display Server | Wayland |
| QML Framework | Qt 6 |
| Monitoring Backend | Python 3 |
| Widget API | Plasma5Support |

Required commands and packages:

- Python 3
- KDE Plasma 6
- `kpackagetool6`
- Plasma5Support QML plugin
- Plasma5Support Executable Data Engine

Verify the environment:

```bash
plasmashell --version
python3 --version
which kpackagetool6
```

Check the Plasma5Support plugin:

```bash
ls /usr/lib64/qt6/qml/org/kde/plasma/plasma5support/
```

Check the Executable Data Engine:

```bash
ls /usr/lib64/qt6/plugins/plasma5support/dataengine/
```

---

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/borgimoatez123/-Vexil-OS-.git
```

Enter the project directory:

```bash
cd Vexil-OS-
```

### 2. Verify the monitoring script

```bash
python3 scripts/monitor.py
```

The script should return a JSON object containing system information.

Example structure:

```json
{
  "kernel": "7.3.3-300.fc45.x86_64",
  "os": "Linux",
  "uptime": 11642,
  "cpu": {
    "name": "Linux CPU",
    "cores": [13.0, 15.7, 12.3, 11.9],
    "total": 11.9
  },
  "memory": {
    "total": 16637489152,
    "used": 7751962624,
    "free": 3016486912,
    "percent": 46.6
  }
}
```

The values above are illustrative. Actual results depend on the machine and its current workload.

### 3. Configure the monitoring script path

Before installing, open:

```bash
nano contents/ui/main.qml
```

Locate the Python command used by the Executable Data Engine.

Update the absolute path to match your local project directory:

```qml
connectedSources: [
    "python3 /home/YOUR_USERNAME/Projects/vexil/scripts/monitor.py"
]
```

Replace `YOUR_USERNAME` and the project path with your actual location.

**Important:** The current alpha implementation uses an absolute path. This will be replaced by a portable path in a future release.

### 4. Install the Plasma widget

From the project directory:

```bash
kpackagetool6 --type Plasma/Applet --install .
```

If the widget is already installed:

```bash
kpackagetool6 --type Plasma/Applet --upgrade .
```

### 5. Add the widget to the desktop

1. Right-click the KDE Plasma desktop.
2. Select **Enter Edit Mode**.
3. Open **Add Widgets**.
4. Search for **Vexil OS**.
5. Drag the widget onto the desktop.
6. Position it where you want.

### 6. Restart Plasma if necessary

```bash
systemctl --user restart plasma-plasmashell.service
```

---

## Monitoring Data

The monitoring backend exposes the following logical data groups:

| Group | Information |
|---|---|
| System | Kernel, OS, uptime |
| CPU | Processor name, total usage, per-core usage |
| Memory | Total, used, free, buffers, cache, swap |
| zRAM | Data size, compressed size, algorithm |
| Network | Interface, IP, download, upload |
| Disks | Root and home usage |

### Update Interval

The current widget requests monitoring updates every:

**2 seconds**

This value can be adjusted in `main.qml`.

---

## Troubleshooting

### Widget displays Loading...

Check that the Python monitoring script works:

```bash
python3 ~/Projects/vexil/scripts/monitor.py
```

If the script does not return JSON, investigate the Python script before debugging the QML interface.

### Widget displays empty values

Verify:

- The script path in `main.qml`.
- Python 3 is installed.
- The Executable Data Engine is available.
- Plasma5Support is installed.
- The script returns valid JSON.

### Widget fails to load

Inspect Plasma logs:

```bash
journalctl --user -b -u plasma-plasmashell.service
```

Check QML imports and widget metadata.

### Widget does not update

Verify the `DataSource` configuration and the Executable Data Engine connection.

---

## Development Workflow

### Clone and configure

```bash
git clone https://github.com/borgimoatez123/-Vexil-OS-.git
cd Vexil-OS-
```

### Test the Python backend

```bash
python3 scripts/monitor.py
```

### Update the widget

Edit:

```bash
nano contents/ui/main.qml
```

### Reinstall changes

```bash
kpackagetool6 --type Plasma/Applet --upgrade .
```

### Restart Plasma

```bash
systemctl --user restart plasma-plasmashell.service
```

### Commit changes

```bash
git add .
git commit -m "Describe your changes"
git push
```

---

## Roadmap

### Version 0.1.0-alpha — Current Development

- [x] Custom Vexil OS branding
- [x] KDE Plasma 6 widget
- [x] Python monitoring backend
- [x] CPU per-core monitoring
- [x] RAM monitoring
- [x] zRAM monitoring
- [x] Network monitoring
- [x] Disk monitoring
- [x] JSON communication
- [x] Desktop integration

### Version 0.2.0 — Planned

- [ ] Portable monitoring script path
- [ ] Improve process lifecycle management
- [ ] Improve monitoring error handling
- [ ] CPU history graphs
- [ ] Network history graphs
- [ ] Improved responsive layout
- [ ] Widget configuration options
- [ ] Performance optimization

### Version 0.3.0 — Planned

- [ ] Advanced system statistics
- [ ] Temperature monitoring
- [ ] GPU monitoring
- [ ] Disk I/O monitoring
- [ ] Customizable themes
- [ ] Multiple widget layouts

### Future Goals

- Dedicated Vexil desktop environment configuration
- Custom KDE Plasma theme
- Custom application dock
- Unified desktop visual identity
- Portable installation and configuration tools

---

## Design Philosophy

Vexil follows three main principles:

**Minimalism:** Display useful information without unnecessary interface elements.

**Visibility:** Keep important system statistics accessible directly from the desktop.

**Integration:** Build on KDE Plasma instead of creating an entirely separate desktop environment.

---

## Current Limitations

Vexil OS is an early alpha project.

- Developed primarily for Fedora Linux with KDE Plasma 6.
- The current Python script path is machine-specific.
- The widget depends on Plasma5Support compatibility APIs.
- Monitoring availability depends on the underlying Linux system interfaces.
- Hardware temperature and GPU monitoring are not currently implemented.
- Compatibility with other distributions and desktop environments has not been verified.

---

## Contributing

Contributions, suggestions, and bug reports are welcome.

For changes:

1. Fork the repository.
2. Create a feature branch.
3. Implement and test your changes.
4. Commit your work.
5. Open a Pull Request.

---

## Author

**Moatez Borji**

GitHub: [@borgimoatez123](https://github.com/borgimoatez123)

Project: [Vexil OS](https://github.com/borgimoatez123/-Vexil-OS-)

---

## License

License selection is pending.

Until a license is added, the repository should be treated as an all-rights-reserved project. Do not assume that public visibility grants permission to reuse or redistribute the source code.

---

**Vexil OS — Your system. Your desktop. Your vision.**
