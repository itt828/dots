import Quickshell
import Quickshell.Io
import qs.app
import qs.features.screenTools
import qs.features.search.launcher

Scope {
    IpcHandler {
        target: "search"

        function open(): string {
            SearchService.open();
            return SearchService.visible ? "visible" : "hidden";
        }

        function close(): string {
            SearchService.close();
            return SearchService.visible ? "visible" : "hidden";
        }

        function toggle(): string {
            SearchService.toggle();
            return SearchService.visible ? "visible" : "hidden";
        }

        function lens(): string {
            Actions.trigger("screen.lens", "", "");
            return LensService.selecting ? "selecting" : "busy";
        }
    }
}
