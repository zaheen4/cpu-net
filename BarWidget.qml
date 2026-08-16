import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Network speed meter for the bar: live download/upload rates from
// net_speed.sh, rendered as fixed-width parts so the slot never resizes.
// Any click forces a refresh; hover shows the rate tooltip. No panel/sys
// polling -- btop covers system details.
BarWidget {
  id: root
  moduleName: "cpu-net"

  property var netData: null
  property bool interactive: true
  property bool concealed: false

  readonly property string netScript: Qt.resolvedUrl("net_speed.sh").toString().replace(/^file:\/\//, "")

  readonly property var parts: {
    return Model.netParts(root.netData)
  }
  readonly property string barLabelText: Model.barText(parts)
  readonly property bool hasVisualContent: barLabelText !== ""

  function refresh() {
    if (!netProc.running) netProc.running = true
  }

  function triggerPress(button) {
    if (root.bar) root.bar.hideTooltip(root)
    root.refresh()
  }

  readonly property bool tooltipHovered: visible && interactive && !concealed && mouseArea.containsMouse

  function updateTooltip() {
    var net = root.netData || {}
    var down = Math.max(0, Number(net.downKBs) || 0)
    var up = Math.max(0, Number(net.upKBs) || 0)
    var line = "↓ " + Model.fmtRate(down) + "/s   ↑ " + Model.fmtRate(up) + "/s"
    if (root.bar) root.bar.showTooltip(root, line)
  }

  visible: hasVisualContent
  implicitWidth: contentRow.implicitWidth + Style.spaceReal(2)
  implicitHeight: barSize

  onNetDataChanged: updateTooltip()

  Component.onCompleted: refresh()

  Timer {
    id: pollTimer
    interval: Math.max(1000, Number(root.setting("interval", 2500)) || 2500)
    running: true
    repeat: true
    onTriggered: root.refresh()
  }

  Process {
    id: netProc
    command: ["bash", root.netScript]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.netData = Model.parseJson(text)
    }
  }

  IpcHandler {
    target: root.moduleName

    function refresh() { root.broadcast("refresh") }
  }

  Row {
    id: contentRow
    anchors.centerIn: parent
    spacing: Style.space(0)

    // Invisible probe: fixed width for each part so the slot never resizes
    // when a rate changes length (e.g. "340K" -> "1.2M").
    Text {
      id: partWidthProbe
      visible: false
      text: "↓ 99.9M"
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.body
      renderType: Text.NativeRendering
    }

    Repeater {
      model: root.parts

      Text {
        required property var modelData
        width: partWidthProbe.implicitWidth
        text: modelData.icon + " " + modelData.text
        color: root.bar ? root.bar.barForeground : modelData.color
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.body
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
      }
    }
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    onEntered: root.updateTooltip()
    onExited: if (root.bar) root.bar.hideTooltip(root)
    onClicked: function(mouse) {
      root.triggerPress(mouse.button)
    }
  }
}
