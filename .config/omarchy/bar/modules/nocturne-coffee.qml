import QtQuick
import Quickshell.Io
import qs.Ui
import qs.Commons

BarWidget {
  id: root
  moduleName: "nocturne-coffee"
  property bool awake: false
  property bool recording: false
  implicitWidth: Math.max(Style.bar.statusSlot, controls.implicitWidth)
  implicitHeight: Math.max(Style.bar.statusSlot, controls.implicitHeight)

  function refresh() {
    if (!checkAwake.running) checkAwake.running = true
    if (!checkRecording.running) checkRecording.running = true
  }
  function toggle() {
    if (change.running) return
    change.command = awake
      ? ["systemctl", "--user", "stop", "nocturne-keep-awake.service"]
      : ["systemd-run", "--user", "--unit=nocturne-keep-awake", "--collect", "/run/current-system/sw/bin/systemd-inhibit", "--what=idle:sleep", "--who=Nocturne coffee cup", "--why=Keep screen and system awake", "--mode=block", "/run/current-system/sw/bin/sleep", "infinity"]
    change.running = true
  }
  Process {
    id: checkAwake
    command: ["systemctl", "--user", "is-active", "--quiet", "nocturne-keep-awake.service"]
    onExited: function(code) { root.awake = code === 0 }
  }
  Process {
    id: checkRecording
    command: ["systemctl", "--user", "is-active", "--quiet", "nocturne-screen-recording.service"]
    onExited: function(code) { root.recording = code === 0 }
  }
  Process { id: change; onExited: Qt.callLater(root.refresh) }
  Timer { interval: 1500; repeat: true; running: true; triggeredOnStart: true; onTriggered: root.refresh() }
  ShellIpc {
    target: "nocturne.coffee"
    function toggle(): void { root.toggle() }
    function state(): string { return root.awake ? "on" : "off" }
  }
  HoverHandler { id: hover }
  Row {
    id: controls
    anchors.right: parent.right
    BarIconButton {
      bar: root.bar
      text: ""
      slotSize: Style.bar.statusSlot
      visible: root.awake || hover.hovered ? 1 : 0
      tooltipText: root.awake ? "Allow idle and sleep" : "Keep awake"
      onPressed: function(button) { if (button === Qt.LeftButton) root.toggle() }
    }
    BarIconButton {
      bar: root.bar
      text: "󰄀"
      slotSize: Style.bar.statusSlot
      visible: hover.hovered
      tooltipText: "Screenshot"
      onPressed: function(button) { if (button === Qt.LeftButton && root.bar) root.bar.run("nocturne-capture-menu screenshot") }
    }
    BarIconButton {
      bar: root.bar
      text: "󰻂"
      slotSize: Style.bar.statusSlot
      visible: root.recording || hover.hovered
      tooltipText: root.recording ? "Stop recording" : "Screen recording"
      onPressed: function(button) { if (button === Qt.LeftButton && root.bar) root.bar.run("nocturne-capture-menu recording") }
    }
  }
}
