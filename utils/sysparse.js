.pragma library

// Parsers for the system services. Each mirrors the matching C++ service in
// caelestia-dots/shell plugin/src/Caelestia/Services.

// First "cpu" line of /proc/stat: the first 7 counters; idle = idle + iowait (cpu.cpp).
function cpuTimes(text) {
  const m = /^cpu\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)/m.exec(text)
  if (!m) return null
  let total = 0
  for (let i = 1; i <= 7; i++) total += Number(m[i])
  return { idle: Number(m[4]) + Number(m[5]), total: total }
}

function cpuPercent(prev, cur) {
  if (!prev || !cur) return 0
  const totalDiff = cur.total > prev.total ? cur.total - prev.total : 0
  const idleDiff = cur.idle > prev.idle ? cur.idle - prev.idle : 0
  return totalDiff > 0 ? 1 - idleDiff / totalDiff : 0
}

// KiB, used = MemTotal - MemAvailable (memory.cpp).
function memInfo(text) {
  const total = Number((/MemTotal:\s*(\d+)/.exec(text) || [])[1] || 0)
  const avail = Number((/MemAvailable:\s*(\d+)/.exec(text) || [])[1] || 0)
  const used = Math.max(0, total - avail)
  return { total: total, used: used, percentage: total > 0 ? used / total : 0 }
}

// Received and sent bytes over every interface except lo (networkusage.cpp).
function netBytes(text) {
  let rx = 0, tx = 0
  for (const line of String(text).split("\n")) {
    const colon = line.indexOf(":")
    if (colon < 0) continue
    if (line.slice(0, colon).trim() === "lo") continue
    const f = line.slice(colon + 1).trim().split(/\s+/)
    if (f.length < 9) continue
    rx += Number(f[0]); tx += Number(f[8])
  }
  return { rx: rx, tx: tx }
}

// `lsblk -J -b -o NAME,TYPE,FSSIZE,FSAVAIL,MOUNTPOINTS` folded into one entry per physical
// disk, root disk first, then by name (storage.cpp: mounted filesystems summed per disk,
// used = total - available, zram skipped).
function disksFromLsblk(json) {
  const out = []
  for (const disk of (json && json.blockdevices) || []) {
    if (disk.type !== "disk" || /^zram/.test(disk.name)) continue
    let used = 0, total = 0, hasRoot = false
    const seen = {}
    const walk = node => {
      if (node.fssize !== null && node.fssize !== undefined && !seen[node.name]) {
        seen[node.name] = true
        total += Number(node.fssize)
        used += Math.max(0, Number(node.fssize) - Number(node.fsavail || 0))
        if ((node.mountpoints || []).indexOf("/") >= 0) hasRoot = true
      }
      for (const c of node.children || []) walk(c)
    }
    walk(disk)
    if (total > 0) out.push({ mount: disk.name, used: used, total: total, free: total - used, perc: used / total, hasRoot: hasRoot })
  }
  out.sort((a, b) => a.hasRoot !== b.hasRoot ? (a.hasRoot ? -1 : 1) : (a.mount < b.mount ? -1 : a.mount > b.mount ? 1 : 0))
  return out
}

// The hwmon whose temp1 is the CPU package temperature.
function pickCpuTempHwmon(entries) {
  for (const want of ["coretemp", "k10temp", "zenpower"]) {
    const e = entries.find(x => x.name === want)
    if (e) return e.path
  }
  return ""
}

// Reading usage or temperature from a runtime-suspended NVIDIA GPU wakes it up, so only
// a device that is already awake is read.
function gpuMayRead(runtimeStatus) {
  return String(runtimeStatus).trim() === "active"
}

// gpu.cpp cleanName.
function cleanName(s) {
  return String(s).replace(/\(R\)|\(TM\)|Graphics/gi, "").replace(/\s+/g, " ").trim()
}

// `nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits`.
function nvidiaSmi(text) {
  const f = String(text).trim().split(",").map(s => Number(s.trim()))
  if (f.length < 2 || !isFinite(f[0]) || !isFinite(f[1])) return null
  return { percentage: f[0] / 100, temperature: f[1] }
}

// The name inside the last [...] of a pci.ids device line, as gpu.cpp takes it from lspci.
function pciBracketName(line) {
  const m = /\[([^\]]+)\][^\[]*$/.exec(String(line))
  return m ? cleanName(m[1]) : cleanName(String(line).replace(/^\s*[0-9a-f]{4}\s+/i, ""))
}
