import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import "./index.css";
import App from "./App";

if ("serviceWorker" in navigator && import.meta.env.PROD) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register(`${import.meta.env.BASE_URL}sw.js`, { scope: import.meta.env.BASE_URL })
      .catch((error) => console.warn("Offline cache registration failed:", error));
  });
}
if ("orientation" in screen && "lock" in screen.orientation) {
  const requestLandscape = () => {
    if (window.matchMedia("(pointer: coarse)").matches && window.matchMedia("(display-mode: standalone)").matches) {
      screen.orientation.lock("landscape").catch(() => undefined);
    }
  };
  window.addEventListener("appinstalled", requestLandscape);
  requestLandscape();
}
createRoot(document.getElementById("root")!).render(
  <StrictMode><App /></StrictMode>
);
