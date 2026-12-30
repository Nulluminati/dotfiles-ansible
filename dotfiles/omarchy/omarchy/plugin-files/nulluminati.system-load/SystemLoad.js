.pragma library

// The counters of the "cpu" lines in /proc/stat, in clock ticks since boot:
// first all cores together, then each one.
function cpuTimes(stat) {
  var samples = []
  var lines = String(stat || "").split("\n")
  for (var i = 0; i < lines.length && lines[i].indexOf("cpu") === 0; i++) {
    var fields = lines[i].trim().split(/\s+/)
    var total = 0
    // Guest time (fields 9 and 10) is already part of user and nice.
    for (var j = 1; j <= 8; j++) total += Number(fields[j])
    if (!isFinite(total)) return []
    samples.push({ total: total, idle: Number(fields[4]) + Number(fields[5]) })
  }
  return samples
}

// Percent busy between two samples of one core, or -1 without two of them.
function cpuPercent(before, after) {
  if (!before || !after || after.total <= before.total) return -1
  return clampPercent(100 * (1 - (after.idle - before.idle) / (after.total - before.total)))
}

// Memory in bytes. "Used" leaves out caches, which the kernel gives back.
function memory(meminfo) {
  function bytes(name) {
    var match = new RegExp("^" + name + ":\\s+(\\d+) kB", "m").exec(meminfo)
    return match ? match[1] * 1024 : NaN
  }
  var total = bytes("MemTotal")
  var available = bytes("MemAvailable")
  if (!(total > 0) || isNaN(available)) return null
  return {
    total: total,
    used: total - available,
    cached: bytes("Cached") + bytes("Buffers") + bytes("SReclaimable") || 0,
    swapTotal: bytes("SwapTotal") || 0,
    swapUsed: bytes("SwapTotal") - bytes("SwapFree") || 0
  }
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

// What details.sh printed. Values stay text, and processes become a list.
function details(output) {
  var result = { processes: [] }
  var lines = String(output || "").split("\n")
  for (var i = 0; i < lines.length; i++) {
    var fields = lines[i].split("\t")
    if (fields[0] === "process" && fields.length >= 5) {
      result.processes.push({
        count: Number(fields[1]),
        ticks: Number(fields[2]),
        memory: Number(fields[3]) * 1024,
        name: fields.slice(4).join(" ").slice(0, 32)
      })
    } else if (fields.length === 2) {
      result[fields[0]] = fields[1]
    }
  }
  return result
}

// The busiest processes between two details() results, sorted by "cpu" or
// "memory". Ticks are out of `elapsed`, those of all cores together, so the
// percentages add up to the CPU's own.
function topProcesses(before, after, elapsed, key, limit) {
  var earlier = {}
  if (before) before.processes.forEach(function(item) { earlier[item.name] = item.ticks })
  return after.processes.map(function(item) {
    var known = earlier.hasOwnProperty(item.name)
    var spent = known && elapsed > 0 ? Math.max(0, item.ticks - earlier[item.name]) : 0
    return { name: item.name, count: item.count, memory: item.memory, cpu: elapsed > 0 ? Math.min(100, 100 * spent / elapsed) : 0 }
  }).sort(function(a, b) {
    return b[key] - a[key] || b.memory - a.memory
  }).slice(0, limit)
}

// Bytes per second read and written between two "read written" counts of
// 512-byte sectors, or null.
function diskRates(before, after, milliseconds) {
  if (!before || !after || !(milliseconds > 0)) return null
  var old = before.split(" ").map(Number)
  var now = after.split(" ").map(Number)
  function rate(i) { return Math.max(0, now[i] - old[i]) * 512 * 1000 / milliseconds }
  return { read: rate(0), write: rate(1) }
}

// "13th Gen Intel(R) Core(TM) i5-13500T" is only useful as "i5-13500T".
function cpuModel(name) {
  return String(name || "")
    .replace(/\((R|TM)\)/gi, "").replace(/^\d+th Gen /, "").replace(/^Intel Core /, "")
    .replace(/ (CPU )?@.*$/, "").replace(/ \d+-Core Processor.*$/, "").trim()
}

function push(history, value, limit) {
  return history.concat([value]).slice(-limit)
}

// An SVG path through a history of percentages, newest at the right edge.
// Closed, it runs along the bottom to make an area.
function chartPath(history, limit, width, height, closed) {
  if (history.length < 2 || !(width > 0) || !(height > 0)) return ""
  var step = width / (limit - 1)
  var start = width - (history.length - 1) * step
  var points = history.map(function(value, i) {
    return (start + i * step).toFixed(2) + " " + (height * (1 - Math.max(0, Math.min(100, value)) / 100)).toFixed(2)
  })
  var line = "M" + points.join(" L")
  return closed ? line + " L" + width + " " + height + " L" + start.toFixed(2) + " " + height + " Z" : line
}

function clampPercent(value) {
  return Math.max(0, Math.min(100, Math.round(value)))
}
