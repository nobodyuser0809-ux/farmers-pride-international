const fs = require("node:fs");
const path = require("node:path");
const esbuild = require("esbuild");

const root = path.resolve(__dirname, "..");
const out = path.join(root, "www");
const files = [
  "index.html",
  "admin.html",
  "privacy.html",
  "config.js",
  "manifest.webmanifest",
  "icon.svg",
  "fpi-logo.png",
  "sw.js"
];

fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });

for (const file of files) {
  const source = path.join(root, file);
  if (!fs.existsSync(source)) {
    throw new Error("Required web asset is missing: " + file);
  }
  fs.copyFileSync(source, path.join(out, file));
}

console.log("FPI web app prepared in ./www");

 // Bundle Capacitor's App plugin locally so native deep links work offline.
esbuild.buildSync({entryPoints:[path.join(root,"scripts/capacitor-app-bridge.js")],bundle:true,platform:"browser",format:"iife",outfile:path.join(out,"capacitor-app-bridge.js")});
