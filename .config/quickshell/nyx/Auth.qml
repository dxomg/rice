pragma Singleton

// Single PAM session shared by every lock-screen surface.
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import qs

Singleton {
    id: root

    property string message: ""
    property bool messageIsError: false
    property bool busy: false
    property string pending: ""

    readonly property string configDirectory: Qt.resolvedUrl("pam.d").toString().replace("file://", "")

    PamContext {
        id: pam
        config: "nyx"
        configDirectory: root.configDirectory

        onResponseRequiredChanged: {
            if (pam.responseRequired && root.pending !== "") {
                const answer = root.pending;
                root.pending = "";
                pam.respond(answer);
            }
        }

        onCompleted: result => {
            root.busy = false;
            root.pending = "";
            if (result === PamResult.Success) {
                root.message = "";
                root.messageIsError = false;
                Ui.unlock();
            } else {
                root.messageIsError = true;
                root.message = result === PamResult.MaxTries ? "Too many attempts" : "Authentication failed";
                pam.active = false;
            }
        }
    }

    function attempt(password: string): void {
        if (password === "")
            return;
        root.busy = true;
        root.message = "";
        root.messageIsError = false;
        root.pending = password;
        if (!pam.active) {
            if (!pam.start()) {
                root.busy = false;
                root.pending = "";
                root.messageIsError = true;
                root.message = "Could not start authentication";
            }
        } else if (pam.responseRequired) {
            const answer = root.pending;
            root.pending = "";
            pam.respond(answer);
        }
    }

    function reset(): void {
        pam.active = false;
        root.pending = "";
        root.busy = false;
        root.message = "";
        root.messageIsError = false;
    }

    IpcHandler {
        target: "auth"
        function state(): string {
            return root.message + "|" + root.messageIsError + "|" + root.busy + "|" + root.pending;
        }
    }
}
