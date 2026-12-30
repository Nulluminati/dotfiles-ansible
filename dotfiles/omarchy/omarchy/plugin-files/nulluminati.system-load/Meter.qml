import QtQuick
import qs.Commons

// A track with one fill, or a second, fainter one behind it.
Rectangle {
  id: root

  property real value: 0
  property real behind: 0
  property color fill: "white"

  implicitHeight: Style.space(6)
  radius: height / 2
  color: Util.alpha(fill, 0.12)

  component Fill: Rectangle {
    property real share: 0
    anchors.left: parent.left
    height: parent.height
    radius: parent.radius
    width: parent.width * Math.max(0, Math.min(1, share))
    Behavior on width { NumberAnimation { duration: Style.duration(200); easing.type: Easing.OutCubic } }
  }

  Fill { share: root.behind; color: Util.alpha(root.fill, 0.25) }
  Fill { share: root.value; color: root.fill }
}
