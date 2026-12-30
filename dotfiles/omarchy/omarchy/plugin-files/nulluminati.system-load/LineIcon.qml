import QtQuick
import QtQuick.Shapes
import "Icons.js" as Icons

// One of the outlines in Icons.js, drawn in a color of the theme.
Item {
  id: root

  property string name: ""
  property color color: "white"
  property real size: 16

  implicitWidth: size
  implicitHeight: size

  Shape {
    width: 24
    height: 24
    scale: root.size / 24
    transformOrigin: Item.TopLeft
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeColor: root.color
      strokeWidth: 2
      fillColor: "transparent"
      capStyle: ShapePath.RoundCap
      joinStyle: ShapePath.RoundJoin
      PathSvg { path: Icons.paths[root.name] || "" }
    }
  }
}
