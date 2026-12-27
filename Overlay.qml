import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Shows Screensaver.qml on every display when the plugin is summoned, until the
// first key, click, scroll or mouse movement. It only runs on demand: to have it
// start when the computer is idle, install it as a native Omarchy screensaver.
Item {
  id: root

  property var shell: null
  property var manifest: null
  property bool shown: false
  property var colors: ({})

  readonly property string pluginId: manifest && manifest.id ? String(manifest.id) : "io.github.nadalbatle.particulas"

  function open(payloadJson) {
    themeColors.running = true
    shown = true
  }

  function close() {
    shown = false
  }

  function dismiss() {
    if (!shown) return
    close()
    if (shell && typeof shell.hide === "function") {
      var id = pluginId
      Qt.callLater(function() { root.shell.hide(id) })
    }
  }

  // The current theme's palette, a "name<tab>#rrggbb" line for each color.
  Process {
    id: themeColors
    command: ["omarchy-theme-color", "--all"]
    stdout: StdioCollector {
      onStreamFinished: {
        var found = ({})
        text.split("\n").forEach(function(line) {
          var pair = line.split("\t")
          if (/^#[0-9a-fA-F]{6}$/.test(pair[1] || "")) found[pair[0]] = pair[1]
        })
        root.colors = found
      }
    }
  }

  Variants {
    model: root.shown ? Quickshell.screens : []

    PanelWindow {
      id: panel

      required property var modelData

      screen: modelData
      color: "black"
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.namespace: "org.omarchy.screensaver"
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

      Screensaver {
        id: scene
        anchors.fill: parent
        enabled: false
        colors: root.colors
      }

      Timer {
        property real began: 0

        interval: Math.round(1000 / scene.fps)
        repeat: true
        running: true
        onRunningChanged: began = Date.now()
        Component.onCompleted: began = Date.now()
        onTriggered: scene.time = (Date.now() - began) / 1000
      }

      Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: root.dismiss()
      }

      // The pointer arrives wherever it already was, so only movement from
      // there counts.
      MouseArea {
        property bool placed: false
        property point origin

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
        cursorShape: Qt.BlankCursor
        onPressed: root.dismiss()
        onWheel: root.dismiss()
        onPositionChanged: function(mouse) {
          if (!placed) {
            origin = Qt.point(mouse.x, mouse.y)
            placed = true
          } else if (Math.abs(mouse.x - origin.x) + Math.abs(mouse.y - origin.y) > 8) {
            root.dismiss()
          }
        }
      }
    }
  }
}
