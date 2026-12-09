#!/usr/bin/env bash
# vps-check — four tests that produce numbers a support ticket can act on.
set -u

say() { printf "%s\n" "$*"; }
hr()  { printf "%s\n" "------------------------------------------------------------"; }

say "vps-check — run this before and after you open a ticket."
hr

say "1) CPU steal (sampled 5 times)"
if command -v top >/dev/null 2>&1; then
  for i in 1 2 3 4 5; do
    top -bn1 | awk '/^%Cpu|^Cpu/ {for(i=1;i<=NF;i++) if($i == "st," || $i == "st") {v=$(i-1); gsub(/,/,"",v); print "   "v"% steal"}}'
    sleep 1
  done
fi
say "   under 2% is normal, sustained over 10% means the host is oversold"
hr

say "2) Disk sequential read, three consecutive runs"
if command -v fio >/dev/null 2>&1; then
  for i in 1 2 3; do
    fio --name=seq$i --rw=read --bs=1M --size=512M --direct=1 --numjobs=1 --ioengine=libaio --iodepth=8 --group_reporting 2>/dev/null | awk -v n=$i '/READ:/ {print "   run "n": "$2" IOPS, "$3}'
  done
else
  say "   fio not installed (apt install fio). Falling back to dd:"
  for i in 1 2 3; do
    dd if=/dev/zero of=/tmp/.vpscheck.$i bs=1M count=512 conv=fdatasync 2>&1 | tail -1 | sed "s/^/   run $i: /"
    sync
    rm -f /tmp/.vpscheck.$i
  done
fi
say "   if run 3 is far below run 1, you are throttled or sharing a saturated host"
hr

say "3) Network: burst vs sustained"
say "   run manually: iperf3 -c <server> -t 30   (watch the first 10s vs the rest)"
hr

say "4) What you actually bought"
say "   virt: $(command -v systemd-detect-virt >/dev/null 2>&1 && systemd-detect-virt || echo unknown)"
say "   kvm = own kernel, openvz/lxc = shared kernel"
hr

say "Paste the output into the ticket. Numbers get answers; adjectives get templates."
