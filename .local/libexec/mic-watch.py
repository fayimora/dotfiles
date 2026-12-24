import json
import re
import subprocess
import time
from pathlib import Path


def stalled():
    result = {}
    for path in Path("/proc/asound").glob("card*/pcm*c/sub*/status"):
        try:
            fields = {k.strip(): v.strip() for k, _, v in
                      (line.partition(":") for line in path.read_text().splitlines())}
        except OSError:
            continue
        if fields.get("state", "").strip() != "RUNNING" or fields.get("hw_ptr", "").strip() != "0":
            continue
        key = tuple(re.findall(r"\d+", str(path)))
        result[key] = fields.get("trigger_time")
    return result


def recover(keys, cooldown):
    sources = json.loads(subprocess.check_output(["pactl", "-f", "json", "list", "sources"], timeout=3))
    for source in sources:
        props = source["properties"]
        key = tuple(props.get("alsa." + k) for k in ("card", "device", "subdevice"))
        if key not in keys or props.get("device.bus") != "usb" or props.get("api.alsa.pcm.stream") != "capture":
            continue
        if source["state"] != "RUNNING" or time.monotonic() < cooldown.get(key, 0):
            continue
        if stalled().get(key) != keys[key]:
            continue
        cooldown[key] = time.monotonic() + 5
        print("Stalled USB capture:", source["name"], flush=True)
        subprocess.run([Path.home()/".local/bin/mic-reset", str(source["index"])], check=True)


def main():
    previous, cooldown = {}, {}
    while True:
        current = stalled()
        stuck = {k: t for k, t in current.items() if t and previous.get(k) == t}
        if stuck:
            recover(stuck, cooldown)
        previous = current
        time.sleep(0.75)


if __name__ == "__main__":
    main()
