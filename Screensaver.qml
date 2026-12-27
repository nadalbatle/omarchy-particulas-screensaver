import QtQuick

// Miles de partículas con el color de acento del tema que giran sueltas y se juntan
// formando OMARCHY. Todo el movimiento lo calcula el vertex shader.
Item {
  id: root

  property real time: 0
  property var colors: ({})
  property int fps: 30
  // Todo se repite cada ocho minutos, sin salto.
  readonly property real clock: time % 480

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
