import QtQuick
import Quickshell.Io
import qs.Ui
import qs.Commons

BarWidget {
  id: root
  moduleName: "nocturne-capture"
  property bool recording: false
  implicitWidth: controls.implicitWidth
  implicitHeight: controls.implicitHeight

  function refresh() { if (!check.running) check.running = true }
  Process {
    id: check
    command: ["systemctl", "--user", "is-active", "--quiet", "nocturne-screen-recording.service"]
    onExited: function(code) { root.recording = code === 0 }
  }
  Timer { interval: 1500; repeat: true; running: true; triggeredOnStart: true; onTriggered: root.refresh() }
  Row {
    id: controls
    HoverHandler { id: hover }
    BarIconButton {
      bar: root.bar
      text: "󰄀"
      slotSize: Style.bar.statusSlot
      opacity: hover.hovered ? 1 : 0
      tooltipText: "Screenshot"
      onPressed: function(button) { if (button === Qt.LeftButton && root.bar) root.bar.run("nocturne-capture-menu screenshot") }
    }
    BarIconButton {
      bar: root.bar
      text: "󰻂"
      slotSize: Style.bar.statusSlot
      opacity: root.recording || hover.hovered ? 1 : 0
      tooltipText: root.recording ? "Stop recording" : "Screen recording"
      onPressed: function(button) { if (button === Qt.LeftButton && root.bar) root.bar.run("nocturne-capture-menu recording") }
    }
  }
}
