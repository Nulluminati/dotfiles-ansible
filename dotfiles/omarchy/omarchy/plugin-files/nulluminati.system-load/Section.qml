import QtQuick
import qs.Commons

// A part of the panel: icon, title and main value on one line, then whatever
// the section shows, then a line of facts.
Column {
  id: root

  property string icon: ""
  property string title: ""
  property string subtitle: ""
  property string value: ""
  property string facts: ""
  property bool alert: false
  property color foreground: "white"
  property color urgent: "white"
  property string fontFamily: Style.font.family

  default property alias content: body.data
  readonly property color dim: Qt.darker(foreground, 1.55)
  readonly property color ink: alert ? urgent : foreground

  spacing: Style.space(8)

  Item {
    width: parent.width
    implicitHeight: valueText.implicitHeight

    LineIcon {
      id: mark
      name: root.icon
      size: Style.space(16)
      color: root.ink
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
    }

    Text {
      id: titleText
      textFormat: Text.PlainText
      anchors.left: mark.right
      anchors.leftMargin: Style.space(8)
      anchors.verticalCenter: parent.verticalCenter
      text: root.title
      color: root.foreground
      font.family: root.fontFamily
      font.pixelSize: Style.font.subtitle
      font.bold: true
    }

    Text {
      textFormat: Text.PlainText
      anchors.left: titleText.right
      anchors.leftMargin: Style.space(8)
      anchors.right: valueText.left
      anchors.rightMargin: Style.space(8)
      anchors.baseline: titleText.baseline
      text: root.subtitle
      color: root.dim
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
      elide: Text.ElideRight
    }

    Text {
      id: valueText
      textFormat: Text.PlainText
      anchors.right: parent.right
      text: root.value
      color: root.ink
      font.family: root.fontFamily
      font.pixelSize: Style.font.heading
      font.bold: true
    }
  }

  Column {
    id: body
    width: parent.width
    spacing: root.spacing
  }

  Text {
    textFormat: Text.PlainText
    visible: text !== ""
    width: parent.width
    text: root.facts
    color: root.dim
    font.family: root.fontFamily
    font.pixelSize: Style.font.bodySmall
    elide: Text.ElideRight
  }
}
