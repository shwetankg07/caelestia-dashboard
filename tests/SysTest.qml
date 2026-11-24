import QtQuick
import "../services"
import "../config"
import "../utils"
import "../utils/sysparse.js" as Sys

// Parsers behind the CPU, memory, network, storage and GPU services, plus the rule that
// nothing polls until something holds a ServiceRef.
Item {
  property bool async: true

  readonly property string stat1: "cpu  100 0 100 700 100 0 0 0 0 0\ncpu0 50 0 50 350 50 0 0 0 0 0\n"
  readonly property string stat2: "cpu  150 0 150 800 100 0 0 0 0 0\n"
  readonly property string meminfo: "MemTotal:       16000000 kB\nMemFree:         1000000 kB\nMemAvailable:    6000000 kB\n"
  readonly property string netdev: "Inter-|   Receive |  Transmit\n face |bytes packets|bytes\n    lo:  5000 10 0 0 0 0 0 0  5000 10 0 0 0 0 0 0\n  wlan0: 1000 9 0 0 0 0 0 0  200 3 0 0 0 0 0 0\nenp1s0: 30 1 0 0 0 0 0 0  4 1 0 0 0 0 0 0\n"
  readonly property var lsblk: ({ blockdevices: [
    { name: "zram0", type: "disk", fssize: null, fsavail: null, mountpoints: ["[SWAP]"] },
    { name: "nvme0n1", type: "disk", fssize: null, fsavail: null, mountpoints: [], children: [
      { name: "nvme0n1p1", type: "part", fssize: 1000, fsavail: 400, mountpoints: ["/boot"] },
      { name: "nvme0n1p2", type: "part", fssize: null, fsavail: null, mountpoints: [], children: [
        { name: "root", type: "crypt", fssize: 10000, fsavail: 2500, mountpoints: ["/home", "/", "/var/log"] } ] } ] },
    { name: "sda", type: "disk", fssize: null, fsavail: null, mountpoints: [], children: [
      { name: "sda1", type: "part", fssize: 500, fsavail: 100, mountpoints: ["/mnt/usb"] } ] },
    { name: "sdb", type: "disk", fssize: null, fsavail: null, mountpoints: [] } ] })

  Component { id: refComp; ServiceRef { service: Cpu } }
  Component { id: allRefs; Item { ServiceRef { service: Memory } ServiceRef { service: Storage } ServiceRef { service: NetworkUsage } ServiceRef { service: Gpu } } }
  Timer { id: ticker; interval: 1300; repeat: true }

  function run(t) {
    const p = Sys.cpuPercent(Sys.cpuTimes(stat1), Sys.cpuTimes(stat2))
    t.check("cpu % = 1 - idle delta / total delta (iowait counts as idle)", Math.abs(p - 0.5) < 1e-9, p)
    t.check("cpu % with no time passed is 0", Sys.cpuPercent(Sys.cpuTimes(stat1), Sys.cpuTimes(stat1)) === 0)

    const m = Sys.memInfo(meminfo)
    t.check("memory used = total - available (KiB)", m.used === 10000000 && m.total === 16000000, JSON.stringify(m))
    t.check("memory percentage", Math.abs(m.percentage - 0.625) < 1e-9)

    const n = Sys.netBytes(netdev)
    t.check("network sums every interface but lo", n.rx === 1030 && n.tx === 204, JSON.stringify(n))

    const d = Sys.disksFromLsblk(lsblk)
    t.check("one entry per physical disk, zram and unmounted disks skipped", d.length === 2 && d[0].mount === "nvme0n1" && d[1].mount === "sda", JSON.stringify(d))
    t.check("disk sums its mounted filesystems (used = size - avail)", d[0].total === 11000 && d[0].used === 8100, JSON.stringify(d[0]))
    t.check("root disk first and flagged", d[0].hasRoot && !d[1].hasRoot)
    t.check("disk perc and free", Math.abs(d[1].perc - 0.8) < 1e-9 && d[1].free === 100)

    t.check("cpu temp prefers coretemp", Sys.pickCpuTempHwmon([{ name: "acer", path: "a" }, { name: "coretemp", path: "c" }]) === "c")
    t.check("cpu temp falls back to k10temp", Sys.pickCpuTempHwmon([{ name: "nvme", path: "n" }, { name: "k10temp", path: "k" }]) === "k")
    t.check("no cpu sensor gives empty path", Sys.pickCpuTempHwmon([{ name: "nvme", path: "n" }]) === "")

    t.check("a suspended dGPU is never read", Sys.gpuMayRead("suspended") === false)
    t.check("a suspending dGPU is never read", Sys.gpuMayRead("suspending") === false)
    t.check("an active dGPU is read", Sys.gpuMayRead("active\n") === true)
    t.check("gpu name cleaned like Caelestia", Sys.cleanName("NVIDIA(R)  GeForce(TM) RTX Graphics") === "NVIDIA GeForce RTX")
    t.check("nvidia-smi csv parsed", JSON.stringify(Sys.nvidiaSmi("37, 52\n")) === JSON.stringify({ percentage: 0.37, temperature: 52 }))

    t.check("services idle with no ServiceRef", Cpu.refCount === 0 && !Cpu.polling && !Memory.polling && !Storage.polling && !NetworkUsage.polling && !Gpu.polling)
    t.info("sysinfo created for " + SysInfo.user)
    const ref = refComp.createObject(this)
    const refs = allRefs.createObject(this)
    t.check("a ServiceRef starts polling", Cpu.refCount === 1 && Cpu.polling)
    let ticks = 0
    const timer = ticker
    timer.start()
    timer.triggered.connect(() => {
      ticks++
      if (ticks < 2) return
      timer.stop()
      t.info("live cpu " + Cpu.percentage.toFixed(3) + " temp " + Cpu.temperature + " name " + Cpu.name)
      t.check("live cpu % in 0..1", Cpu.percentage >= 0 && Cpu.percentage <= 1)
      t.check("live cpu temperature read", Cpu.temperature > 10 && Cpu.temperature < 110, Cpu.temperature)
      t.info("live mem " + (Memory.used / 1048576).toFixed(1) + "/" + (Memory.total / 1048576).toFixed(1) + " GiB, disks " + JSON.stringify(Storage.disks.map(d => d.mount + " " + (d.perc * 100).toFixed(0) + "%" + (d.hasRoot ? " root" : ""))) + ", net down " + NetworkUsage.downloadSpeed.toFixed(0) + " B/s buf " + NetworkUsage.downloadBuffer.count)
      t.info("live gpu type " + Gpu.type + " name " + Gpu.name + " asleep " + Gpu.asleep + " " + Gpu.percentage + " " + Gpu.temperature)
      t.info("sysinfo wm " + SysInfo.wm + " uptime " + SysInfo.uptimeShort + " logo " + SysInfo.osLogo + " default " + SysInfo.isDefaultLogo)
      t.check("sysinfo reads wm and uptime", SysInfo.wm !== "" && SysInfo.uptimeShort !== "")
      t.check("memory read", Memory.total > 0 && Memory.used > 0)
      t.check("root disk found", Storage.disks.length > 0 && Storage.primaryDisk.hasRoot)
      t.check("network buffer fills", NetworkUsage.downloadBuffer.count >= 1)
      t.check("gpu detected with a name", Gpu.type === GpuType.Nvidia && Gpu.name !== "")
      t.check("a sleeping gpu reports no reading", !Gpu.asleep || (Gpu.percentage === 0 && Gpu.temperature === 0))
      refs.destroy()
      ref.destroy()
      Qt.callLater(() => { t.check("destroying the ref stops polling", Cpu.refCount === 0 && !Cpu.polling); t.finish() })
    })
  }
}
