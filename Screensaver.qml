import QtQuick

// Miles de partículas con los colores del tema que giran sueltas y se juntan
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
      property color c0: root.colors.red ?? "#f7768e"
      property color c1: root.colors.orange ?? "#ff9e64"
      property color c2: root.colors.yellow ?? "#e0af68"
      property color c3: root.colors.green ?? "#9ece6a"
      property color c4: root.colors.cyan ?? "#7dcfff"
      property color c5: root.colors.blue ?? "#7aa2f7"
      property color c6: root.colors.magenta ?? "#bb9af7"
      property size view: Qt.size(width, height)
      property real clock: root.clock
      property real first: index * 8000

      anchors.fill: parent
      cullMode: ShaderEffect.NoCulling
      mesh: GridMesh { resolution: Qt.size(8000 * 4 - 1, 1) }
      vertexShader: "particulas.vert.qsb"
      fragmentShader: "particulas.frag.qsb"
    }
  }
}
