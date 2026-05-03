import QtQuick 6.5
import QtQuick.Layouts 6.5
// import QtQuick.Controls 6.5 as Controls
import org.kde.kirigami 2.20 as Kirigami
import org.kde.plasma.components as PlasmaComponents
Item {
    id: fullRep
    required property var rootRef 
    property int maxBufferLatency: 1000

    Layout.minimumWidth: 200
    Layout.minimumHeight: 320
    Layout.preferredWidth: 200
    Layout.preferredHeight: 320
    Layout.maximumWidth: 250
    Layout.maximumHeight: 340

    function normalizeDelayMs(value) {
        var numeric = Number(value);

        if (!isFinite(numeric)) {
            return fullRep.rootRef.delayMs;
        }

        return Math.max(0, Math.round(numeric * 1000) / 1000);
    }

    function formatDelayMs(value) {
        return Number(value).toFixed(3).replace(/\.?0+$/, "");
    }

    function scheduleDelayApply() {
        if (fullRep.rootRef.isActive) {
            delayDebounceTimer.restart();
        }
    }

    function applyDelayValue(value) {
        var normalized = fullRep.normalizeDelayMs(value);

        fullRep.rootRef.delayMs = normalized;
        delayField.text = fullRep.formatDelayMs(normalized);
        fullRep.scheduleDelayApply();
    }

    function normalizeBufferLatency(value) {
        var numeric = Math.round(Number(value));

        if (!isFinite(numeric)) {
            return fullRep.rootRef.bufferLatency;
        }

        return Math.max(0, Math.min(fullRep.maxBufferLatency, numeric));
    }

    function formatBufferLatency(value) {
        return String(Math.round(Number(value)));
    }

    function formatActualBufferLabel(value) {
        var normalized = fullRep.normalizeBufferLatency(value);
        return (normalized * 48) + "/48000";
    }

    function nextBufferStep(value) {
        return fullRep.normalizeBufferLatency(value + 10);
    }

    function previousBufferStep(value) {
        return fullRep.normalizeBufferLatency(value - 10);
    }

    function scheduleBufferApply() {
        if (fullRep.rootRef.isActive) {
            bufferDebounceTimer.restart();
        }
    }

    function applyBufferValue(value) {
        var normalized = fullRep.normalizeBufferLatency(value);

        fullRep.rootRef.bufferLatency = normalized;
        bufferField.text = fullRep.formatBufferLatency(normalized);
        fullRep.scheduleBufferApply();
    }

    Timer {
        id: delayDebounceTimer
        interval: 350
        onTriggered: fullRep.rootRef.reapplyDelay()
    }

    Timer {
        id: bufferDebounceTimer
        interval: 350
        onTriggered: fullRep.rootRef.reapplyBuffer()
    }

    Connections {
        target: fullRep.rootRef

        function onDelayMsChanged() {
            if (!delayField.activeFocus) {
                delayField.text = fullRep.formatDelayMs(fullRep.rootRef.delayMs);
            }
        }

        function onBufferLatencyChanged() {
            if (!bufferField.activeFocus) {
                bufferField.text = fullRep.formatBufferLatency(fullRep.rootRef.bufferLatency);
            }
        }
    }

    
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
      
        ColumnLayout {
            Layout.fillWidth: true

            PlasmaComponents.Label {
                text: "Delay"
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 130
                Layout.preferredHeight: Kirigami.Units.gridUnit * 1.45
                spacing: Kirigami.Units.smallSpacing



                Rectangle {
                    Layout.preferredWidth: parent.height
                    Layout.preferredHeight: parent.height
                              color: Qt.hsla(
                        Kirigami.Theme.backgroundColor.hslHue,
                        Kirigami.Theme.backgroundColor.hslSaturation,
                        Math.min(Kirigami.Theme.backgroundColor.hslLightness + 0.04, 1.0),
                        0.55
                    )
                    radius: Kirigami.Units.smallSpacing

                    PlasmaComponents.ToolButton {
                        anchors.centerIn: parent
                        anchors.margins: 0
                        Layout.preferredWidth: parent.width
                        Layout.preferredHeight: parent.height 
                        text: "-"
                        onClicked: fullRep.applyDelayValue(fullRep.rootRef.delayMs - 500)
                    }
                 }
              

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: parent.height
                              color: Qt.hsla(
                        Kirigami.Theme.backgroundColor.hslHue,
                        Kirigami.Theme.backgroundColor.hslSaturation,
                        Math.min(Kirigami.Theme.backgroundColor.hslLightness + 0.04, 1.0),
                        0.55
                    )
                    radius: Kirigami.Units.smallSpacing
         
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Kirigami.Units.smallSpacing
                        anchors.rightMargin: Kirigami.Units.smallSpacing
                        spacing: 5

                        PlasmaComponents.TextField {
                            id: delayField
                            Layout.fillWidth: true
                            text: fullRep.formatDelayMs(fullRep.rootRef.delayMs)
                            horizontalAlignment: Text.AlignRight
                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                            validator: DoubleValidator {
                                bottom: 0
                                decimals: 3
                            }
                            background: Item {}
                            onTextEdited: {
                                if (text !== "" && acceptableInput) {
                                    fullRep.rootRef.delayMs = fullRep.normalizeDelayMs(text);
                                    fullRep.scheduleDelayApply();
                                }
                            }
                            onEditingFinished: {
                                if (text === "" || !acceptableInput) {
                                    text = fullRep.formatDelayMs(fullRep.rootRef.delayMs);
                                    return;
                                }

                                fullRep.applyDelayValue(text);
                            }
                        }
                        PlasmaComponents.Label {
                            text: "ms"
                        }
                     
                    }
                }

               
                Rectangle {
                    Layout.preferredWidth: parent.height
                    Layout.preferredHeight: parent.height
                              color: Qt.hsla(
                        Kirigami.Theme.backgroundColor.hslHue,
                        Kirigami.Theme.backgroundColor.hslSaturation,
                        Math.min(Kirigami.Theme.backgroundColor.hslLightness + 0.04, 1.0),
                        0.55
                    )
                    radius: Kirigami.Units.smallSpacing
                  
                      PlasmaComponents.ToolButton {
                        anchors.centerIn: parent
                        anchors.margins: 0
                        Layout.preferredHeight: parent.height
                        Layout.preferredWidth: parent.height 
                        text: "+"
                        onClicked: fullRep.applyDelayValue(fullRep.rootRef.delayMs + 500)
                    }
                 }
                            
            }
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
                        fullRep.rootRef.micVolume = Number(value.toFixed(2))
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

        ColumnLayout {
            Layout.fillWidth: true

            PlasmaComponents.Label {
                text: "Latency"
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.maximumWidth: 130
                Layout.preferredHeight: Kirigami.Units.gridUnit * 1.45
                spacing: Kirigami.Units.smallSpacing

                Rectangle {
                    Layout.preferredWidth: parent.height
                    Layout.preferredHeight: parent.height
                    color: Qt.hsla(
                        Kirigami.Theme.backgroundColor.hslHue,
                        Kirigami.Theme.backgroundColor.hslSaturation,
                        Math.min(Kirigami.Theme.backgroundColor.hslLightness + 0.04, 1.0),
                        0.55
                    )
                    radius: Kirigami.Units.smallSpacing

                    

                    PlasmaComponents.ToolButton {
                        anchors.centerIn: parent
                        anchors.margins: 0
                        Layout.preferredWidth: parent.width
                        Layout.preferredHeight: parent.height
                        text: "-"
                        onClicked: fullRep.applyBufferValue(fullRep.previousBufferStep(fullRep.rootRef.bufferLatency))
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: parent.height
                              color: Qt.hsla(
                        Kirigami.Theme.backgroundColor.hslHue,
                        Kirigami.Theme.backgroundColor.hslSaturation,
                        Math.min(Kirigami.Theme.backgroundColor.hslLightness + 0.04, 1.0),
                        0.55
                    )
                    radius: Kirigami.Units.smallSpacing

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Kirigami.Units.smallSpacing
                        anchors.rightMargin: Kirigami.Units.smallSpacing
                        spacing: 5

                        PlasmaComponents.TextField {
                            id: bufferField
                            Layout.fillWidth: true
                            text: fullRep.formatBufferLatency(fullRep.rootRef.bufferLatency)
                            horizontalAlignment: Text.AlignRight
                            inputMethodHints: Qt.ImhDigitsOnly
                            validator: IntValidator {
                                bottom: 0
                                top: fullRep.maxBufferLatency
                            }
                            background: Item {}
                            onTextEdited: {
                                if (text !== "" && acceptableInput) {
                                    fullRep.rootRef.bufferLatency = fullRep.normalizeBufferLatency(text);
                                    fullRep.scheduleBufferApply();
                                }
                            }
                            onEditingFinished: {
                                if (text === "" || !acceptableInput) {
                                    text = fullRep.formatBufferLatency(fullRep.rootRef.bufferLatency);
                                    return;
                                }

                                fullRep.applyBufferValue(text);
                            }
                        }

                        PlasmaComponents.Label {
                            text: "ms"
                        }
                    }
                }

                Rectangle {
                    Layout.preferredWidth: parent.height
                    Layout.preferredHeight: parent.height
                              color: Qt.hsla(
                        Kirigami.Theme.backgroundColor.hslHue,
                        Kirigami.Theme.backgroundColor.hslSaturation,
                        Math.min(Kirigami.Theme.backgroundColor.hslLightness + 0.04, 1.0),
                        0.55
                    )
                    radius: Kirigami.Units.smallSpacing

                    PlasmaComponents.ToolButton {
                        anchors.centerIn: parent
                        anchors.margins: 0
                        Layout.preferredHeight: parent.height
                        Layout.preferredWidth: parent.height
                        text: "+"
                        onClicked: fullRep.applyBufferValue(fullRep.nextBufferStep(fullRep.rootRef.bufferLatency))
                    }
                }
            }
  
            PlasmaComponents.Label {
                text: "Actual Quant/Rate: " + fullRep.formatActualBufferLabel(fullRep.rootRef.bufferLatency)
                font.pointSize: 9
                color: Kirigami.Theme.disabledTextColor
            }
        }
      
    }
        
}
