pragma ComponentBehavior: Bound
import QtQuick 6.5
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    property bool isActive: false
    property real micVolume: 1
    property string scriptPath: Qt.resolvedUrl("../scripts/mic-loopback.sh").toString().replace("file://", "")

    Component.onCompleted: {
        updateStatus();
        console.log("is expanded?", expanded)
    }

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            var stdout = (data.stdout || "").trim();
            console.log("Received data from script:", stdout);
            if (stdout === "active" || stdout === "on"){
                root.isActive = true;   
            } 
            else if (stdout === "inactive" || stdout === "off"){
                root.isActive = false;
            } 
            else if (!isNaN(parseInt(stdout))) {
                console.log("-------------------------->", stdout);
                root.micVolume = stdout;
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

    function toggleLoopback() {
        execScript("toggle");
    }

    function setVolume(volume) {
        execScript("set-volume " + volume)
    }


    compactRepresentation: CompactRepresentation {
        rootRef: root
    }
    fullRepresentation: FullRepresentation { 
        rootRef: root
    }
    preferredRepresentation:  compactRepresentation

}