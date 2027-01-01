#!/bin/sh
# Print what the open panel shows beyond the bar, one "name<TAB>value" a line.
# A sensor that this machine does not have prints nothing.

show() { [ -n "$2" ] && printf '%s\t%s\n' "$1" "$2"; }
read_file() { [ -r "$1" ] && cat "$1" 2>/dev/null; }

for monitor in /sys/class/hwmon/hwmon*; do
  case $(read_file "$monitor/name") in
    coretemp | k10temp) show cpu_temp "$(read_file "$monitor/temp1_input")" ;;
    nvme) show disk_temp "$(read_file "$monitor/temp1_input")" ;;
  esac
done

# Only on the computer that has the fan curve from the dotfiles.
command -v dell-fan-mode >/dev/null && show fan_mode "$(dell-fan-mode status)"

for card in /sys/class/drm/card*/gt/gt0; do
  show gpu_mhz "$(read_file "$card/rps_act_freq_mhz")"
done

show cpu_mhz "$(awk '{ total += $1 } END { if (NR) printf "%d", total / NR / 1000 }' \
  /sys/devices/system/cpu/cpu[0-9]*/cpufreq/scaling_cur_freq 2>/dev/null)"
show cpu_name "$(sed -n 's/^model name[^:]*: //p;T;q' /proc/cpuinfo)"
show uptime "$(cut -d' ' -f1 /proc/uptime)"
show load "$(cut -d' ' -f1-3 /proc/loadavg)"

# Sectors read and written on the disk under /, below any encryption.
source=$(findmnt -no SOURCE / | sed 's/\[.*//')
disk=$(lsblk -nslo NAME,TYPE "$source" 2>/dev/null | awk '$2 == "disk" { print $1; exit }')
show disk_io "$(awk -v disk="$disk" '$3 == disk { print $6, $10 }' /proc/diskstats)"

# Processes by name: how many, their CPU ticks, and the memory in kB that they
# share with no file. grep skips a process that ends while this reads it, where
# awk would stop.
grep -sH '' /proc/[0-9]*/stat /proc/[0-9]*/statm | awk -v page="$(($(getconf PAGESIZE) / 1024))" '
  {
    split($0, path, "/")
    pid = path[3]
    content = substr($0, index($0, ":") + 1)
  }
  $0 ~ /^\/proc\/[0-9]+\/statm:/ {
    split(content, pages, " ")
    if (pid in name) memory[name[pid]] += (pages[2] - pages[3]) * page
    next
  }
  {
    start = index(content, "(")
    end = match(content, /\) [A-Za-z] /)
    label = substr(content, start + 1, end - start - 1)
    split(substr(content, end + 2), field, " ")
    # Kernel threads have no address space.
    if (field[21] == 0) label = "kernel"
    name[pid] = label
    count[label]++
    ticks[label] += field[12] + field[13]
  }
  END { for (label in count) printf "process\t%d\t%d\t%d\t%s\n", count[label], ticks[label], memory[label], label }
'
exit 0
