# CachyOS Health Check

A small, read-only health report for CachyOS and Arch Linux. It turns the
usual wall of terminal output into actionable `OK`, `WARN`, and `CRIT`
findings.

It checks:

- pending updates and CPU microcode;
- filesystem usage and Btrfs device-error counters;
- NVMe SMART health when run with `sudo`;
- failed services and periodic SSD trim;
- NVIDIA driver/kernel communication;
- laptop battery health;
- current-boot storage, corruption, and out-of-memory events.

The shareable report deliberately omits usernames, hostnames, IP addresses,
UUIDs, hardware serial numbers, and SMART serials.

## Quick start

```bash
git clone https://github.com/UltraComunista/cachyos-health-check.git
cd cachyos-health-check
./cachyos-health
```

For Btrfs counters and NVMe SMART data:

```bash
sudo ./cachyos-health --plain
```

The command is read-only. `--plain` disables color so the report can be pasted
into a forum post or GitHub issue.

## Exit codes

| Code | Meaning |
| ---: | --- |
| `0` | No warnings found |
| `1` | At least one warning |
| `2` | At least one critical finding |
| `64` | Invalid command-line option |

This makes the tool useful in scripts:

```bash
./cachyos-health --plain > health-report.txt
case $? in
  0) echo "healthy" ;;
  1) echo "review warnings" ;;
  2) echo "critical finding" ;;
esac
```

## Interpreting Btrfs errors

Btrfs device counters are cumulative. A non-zero write counter does not prove
that the SSD is currently failing. Check NVMe SMART, run a scrub, and monitor
whether the counter increases:

```bash
sudo smartctl -a /dev/nvme0
sudo btrfs scrub start -Bd /
sudo btrfs device stats /
```

Do not reset counters until you have saved the report and confirmed the scrub
result.

## Tests

```bash
./tests/test.sh
```

The tests validate shell syntax, the output contract, exit codes, and the
privacy guard for shareable reports.

## Scope

This project diagnoses; it does not automatically “repair” filesystems,
rewrite boot configuration, or reset error counters. Automated repair is
dangerous when the root cause is unknown.

Contributions and hardware-specific reports are welcome.

## License

MIT
