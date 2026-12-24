from pathlib import Path

cpu = [int(x) for x in Path('/proc/stat').read_text().splitlines()[0].split()[1:]]
total = sum(cpu[:8])
idle = cpu[3] + cpu[4]
mem = {}
for line in Path('/proc/meminfo').read_text().splitlines():
    key, value = line.split(':', 1)
    if key in ('MemTotal', 'MemAvailable'):
        mem[key] = int(value.split()[0])

print(total, idle, mem['MemTotal'], mem['MemAvailable'])
