import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "SystemLoad.js" as SystemLoad

Panel {
  id: root
  moduleName: "nulluminati.system-load"
  ipcTarget: "nulluminati.system-load"

  readonly property int historyLength: 60
  readonly property color foreground: bar ? bar.foreground : Commons.Color.foreground
  readonly property color urgent: bar ? bar.urgent : Commons.Color.urgent
  readonly property string fontFamily: bar ? bar.fontFamily : Style.font.family
  readonly property bool vertical: bar ? bar.vertical : false

  property int cpu: -1
  property int gpu: -1
  property var cores: []
  property var memory: null
  property var disk: null
  property string gpuPath: ""
  property string fanPath: ""
  property int fan: -1
  property var cpuHistory: []
  property var gpuHistory: []

  property var cpuSample: []
  property var gpuSample: null

  // From details.sh, which runs only while the panel is open.
  property var details: ({ processes: [] })
  property var diskRates: null
  property var processes: []
  property string sortKey: "cpu"
  property var earlier: null

  readonly property int memoryPercent: memory ? SystemLoad.clampPercent(100 * memory.used / memory.total) : -1
  readonly property int temperature: details.cpu_temp ? Math.round(details.cpu_temp / 1000) : 0
  readonly property bool cpuAlert: cpu >= 90 || temperature >= 95
  readonly property bool memoryAlert: memoryPercent >= 90
  readonly property bool diskAlert: disk !== null && disk.free / disk.total < 0.1

  // The mark under the bar for an open panel spans all the numbers.
  readonly property real openPanelIndicatorWidth: vertical ? 0 : grid.implicitWidth

  readonly property var metrics: {
    var list = [
      { icon: "cpu", value: percent(cpu), alert: cpu >= 90 },
      { icon: "memory", value: percent(memoryPercent), alert: memoryAlert }
    ]
    // Never an alert: a GPU can stay awake all the time with little to do.
    if (gpuPath !== "") list.push({ icon: "gpu", value: percent(gpu), alert: false })
    list.push({ icon: "disk", value: disk ? gigabytes(disk.free) + "G" : "–", alert: diskAlert })
    if (fanPath !== "") list.push({ icon: "fan", value: fan < 0 ? "–" : Commons.I18n.formatNumber(fan), alert: false })
    return list
  }

  function percent(value) {
    return value < 0 ? "–" : Commons.I18n.formatNumber(value) + "%"
  }

  function gigabytes(bytes, decimals) {
    return Commons.I18n.formatNumber(bytes / 1073741824, decimals || 0)
  }

  function facts(list) {
    return list.filter(function(fact) { return fact !== "" }).join(" · ")
  }

  // A sensor that the machine lacks leaves its fact out.
  function fact(key, raw, scale, decimals) {
    var value = Number(raw) * scale
    return value > 0 ? strings.t(key).arg(Commons.I18n.formatNumber(value, decimals)) : ""
  }

  function uptime() {
    var minutes = Math.floor(Number(details.uptime || 0) / 60)
    var hours = Math.floor(minutes / 60)
    if (hours >= 24) return strings.t("days").arg(Commons.I18n.formatNumber(Math.floor(hours / 24))).arg(Commons.I18n.formatNumber(hours % 24))
    return strings.t("hours").arg(Commons.I18n.formatNumber(hours)).arg(Commons.I18n.formatNumber(minutes % 60))
  }

  function size(bytes) {
    return bytes >= 1073741824 ? strings.t("gigabytes").arg(gigabytes(bytes, 1))
      : strings.t("megabytes").arg(Commons.I18n.formatNumber(Math.round(bytes / 1048576)))
  }

  function openBtop() {
    if (bar) bar.run("omarchy-launch-or-focus-tui btop")
    close()
  }

  // The password window needs the keyboard, which the open panel holds.
  function setFanMode(mode) {
    if (mode === details.fan_mode || !bar) return
    bar.run("dell-fan-mode " + mode)
    close()
  }

  function sample() {
    statFile.reload()
    memoryFile.reload()
    if (gpuPath !== "") gpuFile.reload()
    if (fanPath !== "") fanFile.reload()
    if (opened && !detailsProcess.running) detailsProcess.running = true
  }

  function readDetails(text) {
    var next = SystemLoad.details(text)
    var now = { at: Date.now(), ticks: cpuSample.length ? cpuSample[0].total : 0, details: next }
    if (earlier) {
      diskRates = SystemLoad.diskRates(earlier.details.disk_io, next.disk_io, now.at - earlier.at)
      processes = SystemLoad.topProcesses(earlier.details, next, now.ticks - earlier.ticks, sortKey, 6)
    } else {
      processes = SystemLoad.topProcesses(null, next, 0, sortKey, 6)
    }
    earlier = now
    details = next
  }

  function sortBy(key) {
    if (key === sortKey) return
    sortKey = key
    sample()
  }

  onOpenedChanged: {
    // Numbers from the last time it was open are no start for a rate.
    earlier = null
    diskRates = null
    if (opened) sample()
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // CPU and GPU need two samples, so the second one comes soon.
  Timer {
    interval: root.cpu < 0 || (root.opened && !root.diskRates) ? 500 : root.opened ? 2000 : 3000
    running: true
    repeat: true
    onTriggered: root.sample()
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
      var next = SystemLoad.cpuTimes(text())
      var percents = next.map(function(core, i) { return SystemLoad.cpuPercent(root.cpuSample[i], core) })
      root.cpuSample = next
      if (!percents.length || percents[0] < 0) return
      root.cpu = percents[0]
      root.cores = percents.slice(1)
      root.cpuHistory = SystemLoad.push(root.cpuHistory, percents[0], root.historyLength)
    }
  }

  FileView {
    id: memoryFile
    path: "/proc/meminfo"
    onLoaded: root.memory = SystemLoad.memory(text())
  }

  FileView {
    id: gpuFile
    path: root.gpuPath
    onLoaded: {
      var next = { at: Date.now(), asleep: Number(text()) }
      var value = SystemLoad.gpuPercent(root.gpuSample, next)
      root.gpuSample = next
      if (value < 0) return
      root.gpu = value
      root.gpuHistory = SystemLoad.push(root.gpuHistory, value, root.historyLength)
    }
  }

  FileView {
    id: fanFile
    path: root.fanPath
    onLoaded: {
      var speed = parseInt(text(), 10)
      root.fan = isNaN(speed) ? -1 : speed
    }
  }

  // The number of a sensor can change at a boot. dell_smm comes last, because
  // each read of it interrupts the CPU for some milliseconds.
  Process {
    running: true
    command: ["sh", "-c", "for file in /sys/class/hwmon/hwmon*/fan*_input; do [ -r \"$file\" ] || continue; last=$file; [ \"$(cat \"${file%/*}/name\")\" = dell_smm ] || break; done; echo \"$last\""]
    stdout: StdioCollector { onStreamFinished: root.fanPath = text.trim() }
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

  Process {
    id: detailsProcess
    command: [decodeURIComponent(String(Qt.resolvedUrl("details.sh")).replace("file://", ""))]
    stdout: StdioCollector { onStreamFinished: root.readDetails(text) }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    labelVisible: false
    hasVisualContent: true
    fixedWidth: root.vertical ? barSize : grid.implicitWidth + scaledHorizontalMargin * 2
    fixedHeight: root.vertical ? grid.implicitHeight + scaledVerticalPadding * 2 : barSize
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) root.openBtop()
      else root.toggle()
    }

    Grid {
      id: grid
      anchors.centerIn: parent
      columns: root.vertical ? 1 : root.metrics.length
      columnSpacing: Style.space(12)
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
          spacing: Style.space(5)
          horizontalItemAlignment: Grid.AlignHCenter
          verticalItemAlignment: Grid.AlignVCenter

          LineIcon {
            name: metric.modelData.icon
            size: Style.bar.iconCanvas - 1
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

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(380))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: PanelKeyCatcher {
      anchors.fill: parent
      implicitHeight: column.implicitHeight
      onMoveRequested: function(dx, dy) {
        if (dx !== 0) root.sortBy(dx > 0 ? "memory" : "cpu")
        else flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, flick.contentY + dy * Style.space(60)))
      }
      onActivateRequested: root.openBtop()
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Flickable {
        id: flick
        anchors.fill: parent
        contentHeight: column.implicitHeight
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: interactive

        Column {
          id: column
          width: flick.width
          spacing: Style.space(14)

          PanelHero {
            title: strings.t("title")
            meta: root.details.uptime ? strings.t("meta").arg(root.uptime()).arg(root.details.load || "") : ""
            foreground: root.foreground
            fontFamily: root.fontFamily
            iconComponent: LineIcon { name: "activity"; size: Style.font.display; color: root.foreground }
            trailingControl: PanelActionButton {
              iconText: "󰆍"
              tooltipText: strings.t("openBtop")
              bordered: true
              size: Style.spacing.controlHeight
              foreground: root.foreground
              fontFamily: root.fontFamily
              onClicked: root.openBtop()
            }
          }

          PanelSeparator { foreground: root.foreground }

          Section {
            width: parent.width
            icon: "cpu"
            title: strings.t("cpu")
            subtitle: SystemLoad.cpuModel(root.details.cpu_name)
            value: root.percent(root.cpu)
            alert: root.cpuAlert
            foreground: root.foreground
            urgent: root.urgent
            fontFamily: root.fontFamily
            facts: root.facts([
              root.fact("temperature", root.details.cpu_temp, 0.001, 0),
              root.fact("gigahertz", root.details.cpu_mhz, 0.001, 1)
            ])

            HistoryChart {
              width: parent.width
              history: root.cpuHistory
              limit: root.historyLength
              color: root.foreground
            }

            // One bar for each core.
            Row {
              id: coreRow
              width: parent.width
              height: Style.space(18)
              spacing: Style.space(3)

              Repeater {
                model: root.cores.length

                Rectangle {
                  id: core
                  required property int index
                  readonly property real share: (root.cores[index] || 0) / 100
                  width: (coreRow.width - coreRow.spacing * (root.cores.length - 1)) / root.cores.length
                  height: coreRow.height
                  color: Commons.Util.alpha(root.foreground, 0.08)

                  Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: parent.height * core.share
                    color: core.share >= 0.9 ? root.urgent : root.foreground
                    Behavior on height { NumberAnimation { duration: Style.duration(200); easing.type: Easing.OutCubic } }
                  }
                }
              }
            }
          }

          PanelSeparator { foreground: root.foreground }

          Section {
            width: parent.width
            icon: "memory"
            title: strings.t("memory")
            value: root.percent(root.memoryPercent)
            alert: root.memoryAlert
            foreground: root.foreground
            urgent: root.urgent
            fontFamily: root.fontFamily
            facts: root.memory ? strings.t("memoryFacts")
              .arg(root.gigabytes(root.memory.used, 1)).arg(root.gigabytes(root.memory.total)).arg(root.gigabytes(root.memory.cached, 1)) : ""

            Meter {
              width: parent.width
              value: root.memory ? root.memory.used / root.memory.total : 0
              behind: root.memory ? (root.memory.used + root.memory.cached) / root.memory.total : 0
              fill: root.memoryAlert ? root.urgent : root.foreground
            }

            Item {
              visible: !!root.memory && root.memory.swapTotal > 0
              width: parent.width
              implicitHeight: swapFacts.implicitHeight

              Text {
                id: swapLabel
                textFormat: Text.PlainText
                text: strings.t("swap")
                color: swapFacts.color
                font: swapFacts.font
              }

              Meter {
                anchors.left: swapLabel.right
                anchors.right: swapFacts.left
                anchors.margins: Style.space(10)
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: Style.space(4)
                value: root.memory ? root.memory.swapUsed / root.memory.swapTotal : 0
                fill: root.foreground
              }

              Text {
                id: swapFacts
                textFormat: Text.PlainText
                anchors.right: parent.right
                text: root.memory ? strings.t("swapFacts").arg(root.gigabytes(root.memory.swapUsed, 1)).arg(root.gigabytes(root.memory.swapTotal)) : ""
                color: Qt.darker(root.foreground, 1.55)
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
              }
            }
          }

          PanelSeparator { foreground: root.foreground; visible: root.gpuPath !== "" }

          Section {
            visible: root.gpuPath !== ""
            width: parent.width
            icon: "gpu"
            title: strings.t("gpu")
            subtitle: strings.t("gpuAwake")
            value: root.percent(root.gpu)
            foreground: root.foreground
            urgent: root.urgent
            fontFamily: root.fontFamily
            facts: root.fact("megahertz", root.details.gpu_mhz, 1, 0)

            HistoryChart {
              width: parent.width
              history: root.gpuHistory
              limit: root.historyLength
              color: root.foreground
            }
          }

          PanelSeparator { foreground: root.foreground }

          Section {
            width: parent.width
            icon: "disk"
            title: strings.t("disk")
            subtitle: root.fact("temperature", root.details.disk_temp, 0.001, 0)
            value: root.disk ? strings.t("free").arg(root.gigabytes(root.disk.free)) : "–"
            alert: root.diskAlert
            foreground: root.foreground
            urgent: root.urgent
            fontFamily: root.fontFamily
            facts: root.facts([
              root.disk ? strings.t("diskFacts").arg(root.gigabytes(root.disk.total - root.disk.free)).arg(root.gigabytes(root.disk.total)) : "",
              root.diskRates ? strings.t("diskRates")
                .arg(Commons.I18n.formatNumber(root.diskRates.read / 1048576, 1))
                .arg(Commons.I18n.formatNumber(root.diskRates.write / 1048576, 1)) : ""
            ])

            Meter {
              width: parent.width
              value: root.disk ? 1 - root.disk.free / root.disk.total : 0
              fill: root.diskAlert ? root.urgent : root.foreground
            }
          }

          PanelSeparator { foreground: root.foreground; visible: root.fanPath !== "" }

          Section {
            visible: root.fanPath !== ""
            width: parent.width
            icon: "fan"
            title: strings.t("fan")
            value: root.fan < 0 ? "–" : strings.t("rpm").arg(Commons.I18n.formatNumber(root.fan))
            foreground: root.foreground
            urgent: root.urgent
            fontFamily: root.fontFamily

            ButtonGroup {
              visible: !!root.details.fan_mode
              options: [
                { value: "bios", label: strings.t("fanBios") },
                { value: "curve", label: strings.t("fanCurve") },
                { value: "full", label: strings.t("fanFull") }
              ]
              value: root.details.fan_mode || ""
              foreground: root.foreground
              fontFamily: root.fontFamily
              fontSize: Style.font.bodySmall
              onChanged: function(value) { root.setFanMode(value) }
            }
          }

          PanelSeparator { foreground: root.foreground }

          Item {
            width: parent.width
            implicitHeight: sortButtons.implicitHeight

            PanelSectionHeader {
              anchors.verticalCenter: parent.verticalCenter
              text: strings.t("processes")
              foreground: root.foreground
              fontFamily: root.fontFamily
              fontSize: Style.font.subtitle
            }

            ButtonGroup {
              id: sortButtons
              anchors.right: parent.right
              options: [{ value: "cpu", label: strings.t("cpu") }, { value: "memory", label: strings.t("memory") }]
              value: root.sortKey
              foreground: root.foreground
              fontFamily: root.fontFamily
              fontSize: Style.font.bodySmall
              onChanged: function(value) { root.sortBy(value) }
            }
          }

          Column {
            width: parent.width
            spacing: Style.space(6)

            Repeater {
              model: root.processes

              Item {
                id: process
                required property var modelData
                width: parent.width
                implicitHeight: processName.implicitHeight

                component Cell: Text {
                  textFormat: Text.PlainText
                  color: root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.bodySmall
                }

                Cell {
                  id: processName
                  anchors.left: parent.left
                  width: Math.min(implicitWidth, parent.width * 0.5)
                  text: process.modelData.name
                  elide: Text.ElideRight
                }

                Cell {
                  anchors.left: processName.right
                  anchors.leftMargin: Style.space(6)
                  visible: process.modelData.count > 1
                  text: "×" + Commons.I18n.formatNumber(process.modelData.count)
                  color: Qt.darker(root.foreground, 1.55)
                }

                Cell {
                  anchors.right: processMemory.left
                  text: Commons.I18n.formatNumber(process.modelData.cpu, 1) + "%"
                  color: root.sortKey === "cpu" ? root.foreground : Qt.darker(root.foreground, 1.55)
                }

                Cell {
                  id: processMemory
                  anchors.right: parent.right
                  width: Style.space(70)
                  horizontalAlignment: Text.AlignRight
                  text: root.size(process.modelData.memory)
                  color: root.sortKey === "memory" ? root.foreground : Qt.darker(root.foreground, 1.55)
                }
              }
            }
          }
        }
      }
    }
  }
}
