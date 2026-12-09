# vps-check

Four tests that produce numbers a support ticket can act on.

Most "my VPS is slow" tickets get a template back, because the ticket has no numbers in it.
This script runs the four measurements that actually settle the question, and prints them so you can paste them.

## What it checks

| # | Test | What the number means |
|---|------|-----------------------|
| 1 | CPU steal, sampled 5x | under 2% is normal, sustained over 10% means oversold |
| 2 | Disk sequential read, 3 runs | run 3 far below run 1 = throttled or saturated host |
| 3 | Network burst vs sustained | first 10s at 900 Mbit, rest at 100 = burst allowance, not a port |
| 4 | systemd-detect-virt | kvm = own kernel, openvz/lxc = shared kernel |

## Usage

```bash
curl -fsSL https://raw.githubusercontent.com/rackfjell/vps-check/main/vps-check.sh -o vps-check.sh
chmod +x vps-check.sh
./vps-check.sh
```

No dependencies beyond coreutils. `fio` is optional and the script falls back to `dd`.

## Why this exists

We run [Rackfjell](https://rackfjell.com), offshore hosting paid in cryptocurrency.
We wrote this because "is my VPS throttled" is the single most common question we get,
and the answer is always "send me the numbers".

It works on any VPS, from any provider. There is nothing Rackfjell-specific in it.

## Interpreting the results

- **Steal time above 10% sustained** — the hypervisor is oversubscribed. Open a ticket with the five samples.
- **Third disk run below a third of the first** — either an IOPS cap you did not read about, or a noisy neighbour. Ask which.
- **Network drops after ten seconds** — you bought a burst allowance. Fine for a web server, wrong for a backup node.

## Licence

MIT.

---

More notes on running servers for money: <https://rackfjell.com/blog/>
