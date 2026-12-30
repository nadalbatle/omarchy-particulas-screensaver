pragma ComponentBehavior: Bound
import QtQuick

// Thousands of particles in the theme's accent color that whirl loose and gather
// into OMARCHY. The vertex shader works out all of the motion.
Item {
  id: root

  property real time: 0
  property var colors: ({})
  // Starts at 60 frames a second and steps down until the machine keeps up.
  property int level: 2
  property int fps: [24, 30, 60][level]
  // Everything repeats after eight minutes, without a seam.
  readonly property real clock: time % 480

  // Counts the frames that reach the display, without asking for any.
  Connections {
    target: root.Window.window
    function onFrameSwapped() { pace.frames++ }
  }

  Timer {
    id: pace

    property int frames: 0
    property int slow: 0

    interval: 2000
    repeat: true
    running: root.level > 0
    onTriggered: {
      // No frames at all means the display is off, not slow. It takes two bad
      // counts in a row, so a single hiccup changes nothing.
      slow = frames > 0 && frames < root.fps * interval / 1000 * 0.65 ? slow + 1 : 0
      frames = 0
      if (slow > 1) {
        slow = 0
        root.level--
      }
    }
  }

  Rectangle {
    anchors.fill: parent
    color: root.colors.background ?? "#1a1b26"
  }

  // Where each particle goes, a pixel for each: the wordmark in the top half and the
  // pixel alien in the bottom one.
  Image { id: targets; visible: false; source: "letras.png"; smooth: false }

  // A mesh holds at most 65535 vertices, so three share the particles.
  Repeater {
    model: 3

    ShaderEffect {
      required property int index
      property real first: index * 8000
      property variant letters: targets
      property color accent: root.colors.accent ?? "#7aa2f7"
      property color shine: root.colors.foreground ?? "#c0caf5"
      property size view: Qt.size(width, height)
      property real clock: root.clock

      anchors.fill: parent
      cullMode: ShaderEffect.NoCulling
      mesh: GridMesh { resolution: Qt.size(8000 * 4 - 1, 1) }
      vertexShader: "particulas.vert.qsb"
      fragmentShader: "particulas.frag.qsb"
    }
  }
}
