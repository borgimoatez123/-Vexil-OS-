
#!/usr/bin/env python3
import json
import os
import re
import time
import platform
import socket
import shutil

BASE = os.path.expanduser("~/.cache/vexil")
os.makedirs(BASE, exist_ok=True)
STATE = os.path.join(BASE, "previous.json")

def read_file(path):
    try:
        with open(path) as f:
            return f.read()
    except (OSError, PermissionError):
        return ""

def read_cpu():
    result = {}
    for line in read_file("/proc/stat").splitlines():
        if not line.startswith("cpu") or line.startswith("cpu "):
            continue
        parts = line.split()
        if len(parts) < 5:
            continue
        values = list(map(int, parts[1:]))
        idle = values[3] + (values[4] if len(values) > 4 else 0)
        result[parts[0]] = (sum(values), idle)
    return result

def get_cpu():
    now = read_cpu()
    try:
        with open(STATE) as f:
            old = json.load(f)
    except (OSError, ValueError):
        old = {}

    usage = {}
    for core, (total, idle) in now.items():
        previous = old.get(core)
        if previous:
            dt = total - previous[0]
            di = idle - previous[1]
            usage[core] = round(
                100 * (dt - di) / dt, 1
            ) if dt > 0 else 0
        else:
            usage[core] = 0

    with open(STATE, "w") as f:
        json.dump(now, f)

    return usage

def get_memory():
    values = {}
    for line in read_file("/proc/meminfo").splitlines():
        match = re.match(r"(\w+):\s+(\d+)", line)
        if match:
            values[match.group(1)] = int(match.group(2)) * 1024

    total = values.get("MemTotal", 0)
    free = values.get("MemFree", 0)
    available = values.get("MemAvailable", free)
    used = total - available

    return {
        "total": total,
        "used": used,
        "free": free,
        "buffers": values.get("Buffers", 0),
        "cache": values.get("Cached", 0),
        "percent": round(used * 100 / total, 1) if total else 0,
        "swap_total": values.get("SwapTotal", 0),
        "swap_used": values.get("SwapTotal", 0) - values.get("SwapFree", 0)
    }

def get_zram():
    path = "/sys/block/zram0/mm_stat"
    data = read_file(path).split()
    if len(data) < 2:
        return {"available": False}

    return {
        "available": True,
        "data": int(data[0]),
        "compressed": int(data[1]),
        "algorithm": read_file("/sys/block/zram0/comp_algorithm").strip()
    }

def get_network():
    interface = ""
    for line in read_file("/proc/net/route").splitlines()[1:]:
        fields = line.split()
        if len(fields) > 2 and fields[1] == "00000000":
            interface = fields[0]
            break

    if not interface:
        for name in os.listdir("/sys/class/net"):
            if name != "lo" and os.path.exists(
                f"/sys/class/net/{name}/wireless"
            ):
                interface = name
                break

    if not interface:
        return {"interface": "Disconnected", "ip": "--",
                "download": 0, "upload": 0}

    rx = int(read_file(f"/sys/class/net/{interface}/statistics/rx_bytes") or 0)
    tx = int(read_file(f"/sys/class/net/{interface}/statistics/tx_bytes") or 0)

    state_file = os.path.join(BASE, "network.json")
    now = time.time()
    try:
        with open(state_file) as f:
            old = json.load(f)
    except (OSError, ValueError):
        old = {}

    elapsed = max(now - old.get("time", now), 0.001)
    download = max(0, rx - old.get("rx", rx)) / elapsed
    upload = max(0, tx - old.get("tx", tx)) / elapsed

    with open(state_file, "w") as f:
        json.dump({"time": now, "rx": rx, "tx": tx}, f)

    ip = "--"
    try:
        for item in socket.getaddrinfo(socket.gethostname(), None):
            if item[0] == socket.AF_INET:
                ip = item[4][0]
                break
    except OSError:
        pass

    return {
        "interface": interface,
        "ip": ip,
        "download": round(download),
        "upload": round(upload)
    }

def get_disks():
    result = {}
    for name, path in [("root", "/"), ("home", os.path.expanduser("~"))]:
        try:
            usage = shutil.disk_usage(path)
            result[name] = {
                "used": usage.used,
                "total": usage.total,
                "percent": round(usage.used * 100 / usage.total, 1)
            }
        except OSError:
            result[name] = {"used": 0, "total": 0, "percent": 0}
    return result

def main():
    uptime_data = read_file("/proc/uptime").split()
    uptime_seconds = int(float(uptime_data[0])) if uptime_data else 0

    cores = get_cpu()
    cpu_values = [v for k, v in cores.items() if k != "cpu"]

    result = {
        "kernel": platform.release(),
        "os": platform.system(),
        "uptime": uptime_seconds,
        "cpu": {
            "name": platform.processor() or "Linux CPU",
            "cores": cpu_values,
            "total": round(sum(cpu_values) / len(cpu_values), 1)
                     if cpu_values else 0
        },
        "memory": get_memory(),
        "zram": get_zram(),
        "network": get_network(),
        "disks": get_disks()
    }
    print(json.dumps(result))

if __name__ == "__main__":
    main()
