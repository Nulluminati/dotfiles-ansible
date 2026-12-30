.pragma library

// The counters of the "cpu" line in /proc/stat, in clock ticks since boot.
function cpuTimes(stat) {
  var line = String(stat || "").split("\n")[0].trim().split(/\s+/)
  if (line[0] !== "cpu" || line.length < 9) return null
  var total = 0
  // Guest time (fields 9 and 10) is already part of user and nice.
  for (var i = 1; i <= 8; i++) total += Number(line[i])
  return isFinite(total) ? { total: total, idle: Number(line[4]) + Number(line[5]) } : null
}

// Percent busy between two cpuTimes() samples, or -1 without two of them.
function cpuPercent(before, after) {
  if (!before || !after || after.total <= before.total) return -1
  return clampPercent(100 * (1 - (after.idle - before.idle) / (after.total - before.total)))
}

// Memory in bytes. "Used" leaves out caches, which the kernel gives back.
function memory(meminfo) {
  var total = /^MemTotal:\s+(\d+) kB/m.exec(meminfo)
  var available = /^MemAvailable:\s+(\d+) kB/m.exec(meminfo)
  if (!total || !available) return null
  return { total: total[1] * 1024, used: (total[1] - available[1]) * 1024 }
}

// RC6 is the sleep state of an Intel GPU, counted in milliseconds. Percent
// awake between two { at, asleep } samples, or -1 without two of them.
function gpuPercent(before, after) {
  if (!before || !after || after.at <= before.at || after.asleep < before.asleep) return -1
  return clampPercent(100 * (1 - (after.asleep - before.asleep) / (after.at - before.at)))
}

// The last line of `df -B1 --output=avail,size`.
function disk(output) {
  var fields = String(output || "").trim().split("\n").pop().trim().split(/\s+/).map(Number)
  if (fields.length !== 2 || !(fields[1] > 0)) return null
  return { free: fields[0], total: fields[1] }
}

function clampPercent(value) {
  return Math.max(0, Math.min(100, Math.round(value)))
}
