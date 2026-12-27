import QtQuick
import Quickshell
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "io.github.twitchyzombie.resonance"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰝚"
    tooltipText: "Resonance · Right-click for silent demo"
    onPressed: function(mouseButton) {
      if (mouseButton !== Qt.LeftButton && mouseButton !== Qt.RightButton) return
      const app = Quickshell.env("HOME") + "/.local/bin/resonance"
      Quickshell.execDetached(mouseButton === Qt.RightButton ? [app, "--demo"] : [app])
    }
  }
}
