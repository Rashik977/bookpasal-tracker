#!/usr/bin/env node
// Mobile-viewport screenshot of a BookPasal page. No dependencies (Node >= 22).
// Usage: node .claude/scripts/mobile-shot.mjs <url> <out.png> [wait_ms]
//
// Why not `chromium --headless --window-size=480,1050 --screenshot`? Headless
// Chromium enforces a 500px minimum window, so the page is laid out at 500px
// and cropped to 480: the right edge (BottomNav "Profile", header actions) is
// cut off. This script drives Chromium over the DevTools protocol and sets a
// real 480x1050 mobile viewport (touch, mobile UA, viewport meta honoured).
//
// Pages behind login (next-auth: /cart, /checkout, /orders) need a session:
// set BP_COOKIE to the session cookie value ("name=value") or use the
// claude-in-chrome skill instead.
import { spawn } from "node:child_process";
import { writeFileSync, readFileSync, mkdirSync, mkdtempSync, rmSync, existsSync } from "node:fs";
import { execSync } from "node:child_process";
import { dirname, resolve } from "node:path";
import { tmpdir } from "node:os";
import { join } from "node:path";

const [url, out, waitArg] = process.argv.slice(2);
if (!url || !out) {
  console.error("usage: node mobile-shot.mjs <url> <out.png> [wait_ms]");
  process.exit(2);
}
const waitMs = Number(waitArg ?? 6000);
const W = 480, H = 1050;

// Browser: $BP_CHROME, else a known install path (Windows/macOS), else PATH.
const knownPaths = [
  process.env.BP_CHROME,
  "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe",
  "C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe",
  process.env.LOCALAPPDATA && `${process.env.LOCALAPPDATA}\\Google\\Chrome\\Application\\chrome.exe`,
  "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
  "C:\\Program Files\\Microsoft\\Edge\\Application\\msedge.exe",
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
  "/Applications/Chromium.app/Contents/MacOS/Chromium",
].filter(Boolean);
const finder = process.platform === "win32" ? "where" : "command -v";
const browser = knownPaths.find((p) => existsSync(p)) ??
  ["chromium", "chromium-browser", "google-chrome", "google-chrome-stable", "chrome", "msedge"].find((b) => {
    try { execSync(`${finder} ${b}`, { stdio: "ignore" }); return true; } catch { return false; }
  });
if (!browser) { console.error("ERROR: no Chrome/Chromium/Edge found. Set BP_CHROME to its path."); process.exit(1); }

const profile = mkdtempSync(join(tmpdir(), "bp-shot-"));
const proc = spawn(browser, [
  "--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run",
  "--remote-debugging-port=0", `--user-data-dir=${profile}`, "about:blank",
], { stdio: ["ignore", "ignore", "pipe"] });

const cleanup = () => { try { proc.kill(); } catch {} try { rmSync(profile, { recursive: true, force: true }); } catch {} };
const fail = (msg) => { console.error(`ERROR: ${msg}`); cleanup(); process.exit(1); };
setTimeout(() => fail("timed out after 60s"), 60000).unref();

// Find the DevTools port: from stderr, or from the DevToolsActivePort file
// Chrome writes into the profile (the reliable path on Windows).
const port = await new Promise((res, rej) => {
  let buf = "";
  proc.stderr.on("data", (d) => {
    buf += d;
    const m = buf.match(/DevTools listening on ws:\/\/[^:]+:(\d+)\//);
    if (m) res(m[1]);
  });
  const portFile = join(profile, "DevToolsActivePort");
  const poll = setInterval(() => {
    try {
      const p = readFileSync(portFile, "utf8").split(/\r?\n/)[0].trim();
      if (p) { clearInterval(poll); res(p); }
    } catch {}
  }, 200);
  proc.on("exit", () => { clearInterval(poll); rej(new Error("browser exited early")); });
}).catch((e) => fail(e.message));

const targets = await (await fetch(`http://127.0.0.1:${port}/json`)).json();
const page = targets.find((t) => t.type === "page");
const ws = new WebSocket(page.webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener("open", r, { once: true }));

let id = 0;
const pending = new Map();
ws.addEventListener("message", (e) => {
  const msg = JSON.parse(e.data);
  if (msg.id && pending.has(msg.id)) {
    const { res, rej } = pending.get(msg.id);
    pending.delete(msg.id);
    msg.error ? rej(new Error(msg.error.message)) : res(msg.result);
  }
});
const send = (method, params = {}) => new Promise((res, rej) => {
  const i = ++id; pending.set(i, { res, rej });
  ws.send(JSON.stringify({ id: i, method, params }));
});

try {
  await send("Page.enable");
  await send("Network.enable");
  await send("Emulation.setDeviceMetricsOverride", { width: W, height: H, deviceScaleFactor: 1, mobile: true });
  await send("Emulation.setTouchEmulationEnabled", { enabled: true });
  await send("Network.setUserAgentOverride", {
    userAgent: "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0 Mobile Safari/537.36",
  });
  if (process.env.BP_COOKIE) {
    const [name, ...rest] = process.env.BP_COOKIE.split("=");
    await send("Network.setCookie", { name, value: rest.join("="), url });
  }
  await send("Page.navigate", { url });
  await new Promise((r) => setTimeout(r, waitMs));
  const vp = await send("Runtime.evaluate", { expression: "innerWidth + 'x' + innerHeight", returnByValue: true });
  const { data } = await send("Page.captureScreenshot", { format: "png", clip: { x: 0, y: 0, width: W, height: H, scale: 1 } });
  const outAbs = resolve(out);
  mkdirSync(dirname(outAbs), { recursive: true });
  writeFileSync(outAbs, Buffer.from(data, "base64"));
  console.log(`OK: ${outAbs} (page viewport ${vp.result.value}, waited ${waitMs}ms)`);
} catch (e) {
  fail(e.message);
}
ws.close();
// Let the browser exit before deleting its profile (Windows locks open files).
await new Promise((r) => { proc.once("exit", r); proc.kill(); setTimeout(r, 3000); });
cleanup();
process.exit(0);
