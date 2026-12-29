import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import "./index.css";
import App from "./App";

if ("serviceWorker" in navigator && import.meta.env.PROD && !window.location.protocol.startsWith("tauri")) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register(`${import.meta.env.BASE_URL}sw.js`, { scope: import.meta.env.BASE_URL })
      .catch((error) => console.warn("Offline cache registration failed:", error));
  });
}
const orientation = screen.orientation as ScreenOrientation & { lock?: (value: string) => Promise<void> };
if (typeof orientation.lock === "function") {
  const requestLandscape = () => {
    if (window.matchMedia("(pointer: coarse)").matches && window.matchMedia("(display-mode: standalone)").matches) {
      orientation.lock!("landscape").catch(() => undefined);
    }
  };
  window.addEventListener("appinstalled", requestLandscape);
  requestLandscape();
}
// Android and Windows packages embed the complete Vite bundle; no remote app URL is required at launch.
createRoot(document.getElementById("root")!).render(
  <StrictMode><App /></StrictMode>
);
