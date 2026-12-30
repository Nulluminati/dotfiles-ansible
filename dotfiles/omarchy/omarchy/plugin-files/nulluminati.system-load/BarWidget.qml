import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "SystemLoad.js" as SystemLoad

BarWidget {
  id: root
  moduleName: "nulluminati.system-load"

  property int cpu: -1
  property int gpu: -1
  property var memory: null
  property var disk: null
  property string loadAverage: ""
  property string gpuPath: ""

  property var cpuSample: null
  property var gpuSample: null

  readonly property int memoryPercent: memory ? SystemLoad.clampPercent(100 * memory.used / memory.total) : -1
  readonly property int diskFreePercent: disk ? SystemLoad.clampPercent(100 * disk.free / disk.total) : -1

  readonly property var metrics: {
    var list = [
      { icon: "󰻠", value: percent(cpu), alert: cpu >= 90 },
      { icon: "󰍛", value: percent(memoryPercent), alert: memoryPercent >= 90 }
    ]
    if (gpuPath !== "") list.push({ icon: "󰢮", value: percent(gpu), alert: gpu >= 90 })
    list.push({ icon: "󰋊", value: disk ? gigabytes(disk.free) + "G" : "–", alert: disk !== null && diskFreePercent < 10 })
    return list
  }

  function percent(value) {
    return value < 0 ? "–" : Commons.I18n.formatNumber(value) + "%"
  }

  function gigabytes(bytes) {
    return Commons.I18n.formatNumber(Math.round(bytes / 1073741824))
  }

  function tooltip() {
    var lines = []
    if (cpu >= 0) lines.push(strings.t("tooltip.cpu").arg(Commons.I18n.formatNumber(cpu)).arg(loadAverage))
    if (memory) lines.push(strings.t("tooltip.memory").arg(Commons.I18n.formatNumber(memory.used / 1073741824, 1)).arg(gigabytes(memory.total)))
    if (gpu >= 0) lines.push(strings.t("tooltip.gpu").arg(Commons.I18n.formatNumber(gpu)))
    if (disk) lines.push(strings.t("tooltip.disk").arg(gigabytes(disk.free)).arg(gigabytes(disk.total)))
    return lines.join("\n")
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // CPU and GPU need two samples, so the second one comes soon.
  Timer {
    interval: root.cpu < 0 ? 500 : 3000
    running: true
    repeat: true
    onTriggered: {
      statFile.reload()
      memoryFile.reload()
      loadFile.reload()
      if (root.gpuPath !== "") gpuFile.reload()
    }
  }

  Timer {
    interval: 60000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: diskProcess.running = true
  }

  FileView {
    id: statFile
    path: "/proc/stat"
    onLoaded: {
      var sample = SystemLoad.cpuTimes(text())
      root.cpu = SystemLoad.cpuPercent(root.cpuSample, sample)
      root.cpuSample = sample
    }
  }

  FileView {
    id: memoryFile
    path: "/proc/meminfo"
    onLoaded: root.memory = SystemLoad.memory(text())
  }

  FileView {
    id: loadFile
    path: "/proc/loadavg"
    onLoaded: root.loadAverage = text().split(" ")[0]
  }

  FileView {
    id: gpuFile
    path: root.gpuPath
    onLoaded: {
      var sample = { at: Date.now(), asleep: Number(text()) }
      root.gpu = SystemLoad.gpuPercent(root.gpuSample, sample)
      root.gpuSample = sample
    }
  }

  // The number of the GPU's card can change at a boot.
  Process {
    running: true
    command: ["sh", "-c", "for file in /sys/class/drm/card*/gt/gt0/rc6_residency_ms; do [ -r \"$file\" ] && echo \"$file\" && break; done"]
    stdout: StdioCollector { onStreamFinished: root.gpuPath = text.trim() }
  }

  Process {
    id: diskProcess
    command: ["df", "-B1", "--output=avail,size", "/"]
    stdout: StdioCollector { onStreamFinished: root.disk = SystemLoad.disk(text) }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    labelVisible: false
    hasVisualContent: true
    fixedWidth: root.vertical ? root.barSize : grid.implicitWidth + scaledHorizontalMargin * 2
    fixedHeight: root.vertical ? grid.implicitHeight + scaledVerticalPadding * 2 : root.barSize
    tooltipText: root.tooltip()
    onPressed: function(mouseButton) {
      if (root.bar) root.bar.run("omarchy-launch-or-focus-tui btop")
    }

    Grid {
      id: grid
      anchors.centerIn: parent
      columns: root.vertical ? 1 : root.metrics.length
      columnSpacing: Style.space(10)
      rowSpacing: Style.space(8)
      horizontalItemAlignment: Grid.AlignHCenter
      verticalItemAlignment: Grid.AlignVCenter
      scale: button.pressScale

      Repeater {
        model: root.metrics

        Grid {
          id: metric
          required property var modelData
          readonly property color color: modelData.alert ? button.activeColor : button.foreground

          columns: root.vertical ? 1 : 2
          spacing: Style.space(4)
          horizontalItemAlignment: Grid.AlignHCenter
          verticalItemAlignment: Grid.AlignVCenter

          OpticalGlyph {
            width: Style.bar.iconCanvas
            height: Style.bar.iconCanvas
            text: metric.modelData.icon
            fontFamily: button.fontFamily
            fontSize: button.fontSize
            paintedSize: Style.bar.iconSize
            color: metric.color
          }

          // Room for two digits and a sign, so the bar holds still while the
          // numbers change.
          Text {
            textFormat: Text.PlainText
            width: Math.max(implicitWidth, digits.advanceWidth)
            text: metric.modelData.value
            color: metric.color
            font.family: button.fontFamily
            font.pixelSize: root.vertical ? Style.font.caption : button.fontSize
            // Some themes have no color that stands out, so an alert is bold too.
            font.bold: metric.modelData.alert
            renderType: Text.NativeRendering
            horizontalAlignment: root.vertical ? Text.AlignHCenter : Text.AlignLeft

            TextMetrics {
              id: digits
              font.family: button.fontFamily
              font.pixelSize: root.vertical ? Style.font.caption : button.fontSize
              text: "00%"
            }
          }
        }
      }
    }
  }
}
