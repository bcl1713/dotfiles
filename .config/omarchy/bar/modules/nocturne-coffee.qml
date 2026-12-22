import QtQuick
import Quickshell.Io
import qs.Ui
import qs.Commons

BarWidget {
  id: root
  moduleName: "nocturne-coffee"
  property bool awake: false
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  function refresh() { if (!check.running) check.running = true }
  function toggle() {
    if (change.running) return
    change.command = awake
      ? ["systemctl", "--user", "stop", "nocturne-keep-awake.service"]
      : ["systemd-run", "--user", "--unit=nocturne-keep-awake", "--collect", "/run/current-system/sw/bin/systemd-inhibit", "--what=idle:sleep", "--who=Nocturne coffee cup", "--why=Keep screen and system awake", "--mode=block", "/run/current-system/sw/bin/sleep", "infinity"]
    change.running = true
  }

  Process {
    id: check
    command: ["systemctl", "--user", "is-active", "--quiet", "nocturne-keep-awake.service"]
    onExited: function(exitCode) { root.awake = exitCode === 0 }
  }
  Process { id: change; onExited: Qt.callLater(root.refresh) }
  Timer { interval: 2000; repeat: true; running: true; triggeredOnStart: true; onTriggered: root.refresh() }
  ShellIpc {
    target: "nocturne.coffee"
    function toggle(): void { root.toggle() }
    function state(): string { return root.awake ? "on" : "off" }
  }
  HoverHandler { id: hover }
  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    slotSize: Style.bar.statusSlot
    opacity: root.awake || hover.hovered ? 1 : 0
    tooltipText: root.awake ? "Allow idle and sleep" : "Keep awake"
    onPressed: function(b) { if (b === Qt.LeftButton) root.toggle() }
  }
}
