import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "gllrm.performance"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property real previousTotal: 0
  property real previousIdle: 0
  property string cpuText: "--"
  property string memoryText: "-- / --"

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    horizontalMargin: 3
    text: "| CPU " + root.cpuText + " | RAM " + root.memoryText
  }

  Process {
    id: metrics
    command: ["python3", Qt.resolvedUrl("metrics.py").toString().replace(/^file:\/\//, "")]
    stdout: StdioCollector {
      onStreamFinished: {
        const values = text.trim().split(/\s+/).map(Number)
        if (values.length !== 4 || values.some(isNaN) || values[2] <= 0) return
        const delta = values[0] - root.previousTotal
        if (root.previousTotal > 0 && delta > 0)
          root.cpuText = String(Math.max(0, Math.min(100, Math.round(100 * (1 - (values[1] - root.previousIdle) / delta))))).padStart(2, "0") + "%"
        root.previousTotal = values[0]
        root.previousIdle = values[1]
        root.memoryText = ((values[2] - values[3]) / 1048576).toFixed(1) + " / " + (values[2] / 1048576).toFixed(1) + " GB"
      }
    }
  }

  Timer {
    interval: 3000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!metrics.running) metrics.running = true
  }
}
