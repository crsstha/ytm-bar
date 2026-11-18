import QtQuick
import "."
import QtQuick.Shapes

// One of the design's SVG icons, stroked (2px on 24) or solid.
Item {
  id: icon
  property string name: ""
  property color color: Theme.white(0.55)
  property real size: 16
  property real stroke: 2
  readonly property bool solid: name.endsWith("Fill")
  width: size
  height: size

  Shape {
    width: 24
    height: 24
    scale: icon.size / 24
    transformOrigin: Item.TopLeft
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      strokeColor: icon.solid ? "transparent" : icon.color
      strokeWidth: icon.solid ? 0 : icon.stroke
      fillColor: icon.solid ? icon.color : "transparent"
      capStyle: ShapePath.RoundCap
      joinStyle: ShapePath.RoundJoin
      PathSvg { path: Theme.icons[icon.name] || "" }
    }
  }
}
