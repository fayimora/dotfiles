"""Log memory totals and top consumers, never command lines or window titles."""
from collections import Counter
from pathlib import Path
from time import monotonic, sleep

PROC = Path("/proc")


def read_kib(path, keys):
    values = {}
    with path.open() as lines:
        for line in lines:
            key, _, value = line.partition(":")
            if key in keys:
                values[key] = int(value.split()[0])
    return values


def consumers():
    # Anonymous resident memory avoids counting shared libraries over and over.
    groups = Counter()
    processes = Counter()
    for status in PROC.glob("[0-9]*/status"):
        proc = status.parent
        try:
            kib = read_kib(status, {"RssAnon"}).get("RssAnon", 0)
            if not kib:
                continue
            unit = (proc / "cgroup").read_text().strip().split("/")[-1]
            name = (proc / "comm").read_text(errors="replace").strip()
        except OSError:  # The process may have exited.
            continue
        groups[unit] += kib
        processes[f"{name}[{proc.name}]"] = kib

    for label, totals in (("groups", groups), ("processes", processes)):
        top = ", ".join(f"{name!r}={size // 1024}" for name, size in totals.most_common(8))
        print(f"RssAnon MiB by {label}: {top}", flush=True)


def monitor():
    next_sample = 0
    while True:
        mem = read_kib(PROC / "meminfo", {"MemAvailable", "SwapTotal", "SwapFree"})
        available = mem["MemAvailable"]
        swap = mem["SwapTotal"] - mem["SwapFree"]
        now = monotonic()
        if now >= next_sample or available < 12 * 1024**2:
            print(f"MiB: available={available // 1024} swap_used={swap // 1024}", flush=True)
            consumers()
            next_sample = now + 300
        sleep(10)


if __name__ == "__main__":
    monitor()
