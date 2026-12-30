import QtQuick

// Miles de partículas con el color de acento del tema que giran sueltas y se juntan
// formando OMARCHY. Todo el movimiento lo calcula el vertex shader.
Item {
  id: root

  property real time: 0
  property var colors: ({})
  // Empieza a 60 imágenes por segundo y, si el equipo no llega, baja hasta que va fluido.
  property int level: 2
  property int fps: [24, 30, 60][level]
  // Todo se repite cada ocho minutos, sin salto.
  readonly property real clock: time % 480

  // Cuenta las imágenes que salen de verdad, sin pedir ninguna.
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
      // Sin ninguna imagen, la pantalla está apagada: eso no es ir lento. Hacen falta
      // dos medidas malas seguidas, para no bajar por un tirón suelto.
      slow = frames > 0 && frames < root.fps * interval / 1000 * .65 ? slow + 1 : 0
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

  // letras.png guarda el destino de cada partícula: un píxel, una partícula.
  // La mitad de abajo guarda la figura del marcianito.
  Image { id: letras; visible: false; source: "letras.png"; smooth: false }

  // Una malla no admite más de 65535 vértices, así que se reparten en tres.
  Repeater {
    model: 3

    ShaderEffect {
      required property int index
      property variant letters: letras
      // Siempre el color de acento del tema, con un reflejo hacia el del texto
      // en el centro para que la figura tenga volumen.
      readonly property color accent: root.colors.accent ?? "#7aa2f7"
      readonly property color shine: root.colors.foreground ?? "#c0caf5"
      property color c0: accent
      property color c1: accent
      property color c2: mix(accent, shine, .2)
      property color c3: mix(accent, shine, .45)
      property color c4: mix(accent, shine, .2)
      property color c5: accent
      property color c6: accent
      property size view: Qt.size(width, height)
      property real clock: root.clock
      property real first: index * 8000

      function mix(a, b, k) {
        return Qt.rgba(a.r + (b.r - a.r) * k, a.g + (b.g - a.g) * k, a.b + (b.b - a.b) * k, 1)
      }

      anchors.fill: parent
      cullMode: ShaderEffect.NoCulling
      mesh: GridMesh { resolution: Qt.size(8000 * 4 - 1, 1) }
      vertexShader: "particulas.vert.qsb"
      fragmentShader: "particulas.frag.qsb"
    }
  }
}
