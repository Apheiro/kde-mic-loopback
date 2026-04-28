import QtQuick 6.5
import org.kde.kirigami 2.20 as Kirigami

Item {
    id: compactRep
    required property var rootRef 

    Kirigami.Icon {
        id: icon
        anchors.fill: parent
        source: "microphone"
        color: compactRep.rootRef.isActive ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
        
    }

    anchors.margins:1
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        onClicked: mouse => {
            compactRep.rootRef.expanded = !compactRep.rootRef.expanded;
        }        
        cursorShape: Qt.PointingHandCursor 
        Rectangle {
            anchors.fill: parent
            color: mouseArea.containsMouse ? '#0effffff' : "transparent"
            radius: 4
        }
    }
    activeFocusOnTab: true
}