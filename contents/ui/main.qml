pragma ComponentBehavior: Bound
import QtQuick 6.5
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    property bool isActive: false
    property real micVolume: 1
    property real delayMs: 0
    property int bufferLatency: 0
    property string scriptPath: Qt.resolvedUrl("../scripts/mic-loopback.sh").toString().replace("file://", "")

    Component.onCompleted: {
        updateStatus();
    }

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            var stdout = (data.stdout || "").trim();
            var parsedNumber = Number(stdout);
            console.log("Received data from script:", stdout);
            if (sourceName.indexOf("get-volume") !== -1) {
                if (stdout !== "" && isFinite(parsedNumber)) {
                    root.micVolume = parsedNumber;
                }
            }
            else if (stdout === "active" || stdout === "on"){
                root.isActive = true;   
            } 
            else if (stdout === "inactive" || stdout === "off"){
                root.isActive = false;
            }   
            executable.disconnectSource(sourceName);
        }
    }

    function execScript(arg) {
        executable.connectSource("bash \"" + root.scriptPath + "\" " + arg);
    }

    function updateStatus() {
        execScript("status");
        execScript("get-volume");
    }

    function formatLoopbackArgs() {
        return root.delayMs + " " + root.bufferLatency;
    }

    function toggleLoopback() {
        if (root.isActive) {
            execScript("toggle");
        } else {
            execScript("toggle " + root.formatLoopbackArgs());
        }
    }

    function setVolume(volume) {
        execScript("set-volume " + volume)
    }

    function reapplyDelay() {
        if (root.isActive) {
            execScript("restart " + root.formatLoopbackArgs());
        }
    }

    function reapplyBuffer() {
        if (root.isActive) {
            execScript("restart " + root.formatLoopbackArgs());
        }
    }

    // preferredRepresentation:  fullRepresentation

    compactRepresentation: CompactRepresentation {
        rootRef: root
    }
    fullRepresentation: FullRepresentation { 
        rootRef: root
    }

}
