import Quickshell
import Quickshell.Io
import qs.app
import qs.features.controlCenter

Scope {
    IpcHandler {
        target: "control-center"

        function toggle(): string {
            ControlCenterService.toggle();
            return ControlCenterService.visible ? "visible" : "hidden";
        }

        function open(): string {
            Actions.trigger("control-center.home", "", "");
            return ControlCenterService.visible ? "visible" : "hidden";
        }

        function close(): string {
            ControlCenterService.close();
            return ControlCenterService.visible ? "visible" : "hidden";
        }
    }
}
