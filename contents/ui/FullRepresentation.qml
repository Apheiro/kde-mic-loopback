import QtQuick 6.5
import QtQuick.Layouts 6.5
import org.kde.kirigami 2.20 as Kirigami
import org.kde.plasma.components as PlasmaComponents

Item {
    id: fullRep
    required property var rootRef 
    // required property bool isActive
    // required property var toggleLoopbackFn
    // required property var setVolumeFn
    // required property double micVolume


    Layout.minimumWidth: 200
    Layout.minimumHeight: 150
    Layout.preferredWidth: 200
    Layout.preferredHeight: 150
    Layout.maximumWidth: 250
    Layout.maximumHeight: 250

    
    clip: true
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing * 1
        spacing: Kirigami.Units.gridUnit * 0.5
        
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Kirigami.Units.gridUnit * 0.5
            Kirigami.Icon {
                source: fullRep.rootRef.isActive ? "microphone-sensitivity-high" : "microphone-sensitivity-muted"
                color: fullRep.rootRef.isActive ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
                width: Kirigami.Units.iconSizes.small
                height: Kirigami.Units.iconSizes.small
            }
            PlasmaComponents.Label {
                text: "Microphone Settings"
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
            }
        }
        PlasmaComponents.Switch {
            Layout.fillWidth: true
            checked: fullRep.rootRef.isActive
            text: "Loopback"
            onClicked: fullRep.rootRef.toggleLoopback()
        }
        ColumnLayout{
            PlasmaComponents.Label {
                text: "Volume"
            }

            RowLayout{
                PlasmaComponents.Slider {
                    id: volumeSlider
                    property var debounceTimer: Timer {
                        interval: 200  
                        onTriggered: {
                            fullRep.rootRef.setVolume(fullRep.rootRef.micVolume)
                        }
                    }
                    property var initValue: Timer {
                        interval: 100 
                        onTriggered: {
                            volumeSlider.value = fullRep.rootRef.micVolume
                        }
                    }
                    Layout.fillWidth: true
                    from: 0
                    to: 2
                    value: 1
                    onValueChanged: {
                        fullRep.rootRef.micVolume = value.toFixed(2)  
                        console.log("Volume changed to:", fullRep.rootRef.micVolume);
                        debounceTimer.restart()  
                    }
                    Component.onCompleted: {
                         initValue.start() 
                    }
                }

                Rectangle {
                    width: 35
                    height: 20
                    color: "transparent"
                    PlasmaComponents.Label {
                        text: Math.round(fullRep.rootRef.micVolume * 100) + "%"
                        anchors.centerIn: parent
                    }
                }

            }
   
        }

    }
        
}