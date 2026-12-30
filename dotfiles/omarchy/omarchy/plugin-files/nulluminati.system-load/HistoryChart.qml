import QtQuick
import QtQuick.Shapes
import qs.Commons
import "SystemLoad.js" as SystemLoad

// The last samples of a percentage as a line over a faint area.
Item {
  id: root

  property var history: []
  property int limit: 60
  property color color: "white"

  implicitHeight: Style.space(36)

  Rectangle {
    anchors.fill: parent
    radius: Style.cornerRadius
    color: Util.alpha(root.color, 0.05)
  }

  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeWidth: -1
      fillColor: Util.alpha(root.color, 0.14)
      PathSvg { path: SystemLoad.chartPath(root.history, root.limit, root.width, root.height, true) }
    }

    ShapePath {
      strokeColor: root.color
      strokeWidth: 1.5
      fillColor: "transparent"
      joinStyle: ShapePath.RoundJoin
      PathSvg { path: SystemLoad.chartPath(root.history, root.limit, root.width, root.height, false) }
    }
  }
}
