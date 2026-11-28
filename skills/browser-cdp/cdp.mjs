#!/usr/bin/env node
// cdp.mjs — tiny CDP client for your normal, already-running Chrome. Node >= 22, no deps.
//   cdp.mjs tabs | open URL | snap [T] | click N [T] | type N TEXT [T] | eval JS [T] | shot FILE [T]
// T = tab index from `tabs` (default 0). N = element number from `snap`.
// Endpoint, first match: $CDP_URL | DevToolsActivePort in the Chrome profile dir ($CDP_PROFILE
// or the default one — written when remote debugging is enabled at chrome://inspect/#remote-debugging)
// | http://localhost:$CDP_PORT (default 9222, Chrome started with --remote-debugging-port).
import fs from "node:fs"; import os from "node:os";
const [cmd, ...a] = process.argv.slice(2), h = os.homedir();
const die = (m) => { console.error(m); process.exit(1); };

async function endpoint() {
  if (process.env.CDP_URL) return process.env.CDP_URL;
  for (const d of [process.env.CDP_PROFILE, `${h}/Library/Application Support/Google/Chrome`, `${h}/.config/google-chrome`,
    process.env.LOCALAPPDATA && `${process.env.LOCALAPPDATA}/Google/Chrome/User Data`].filter(Boolean)) {
    try { const [p, path] = fs.readFileSync(`${d}/DevToolsActivePort`, "utf8").split("\n"); return `ws://127.0.0.1:${p}${path}`; } catch {} }
  const port = process.env.CDP_PORT || 9222;
  try { return (await (await fetch(`http://localhost:${port}/json/version`)).json()).webSocketDebuggerUrl; }
  catch { die("no browser to attach to — see docs/mode-2-cdp.md"); }
}
const ws = new WebSocket(await endpoint());
await new Promise((r, j) => { ws.onopen = r; ws.onerror = () => j(die("connection refused — enable remote debugging, then click Allow in Chrome")); });
let id = 0; const pend = {};
ws.onmessage = (m) => { const d = JSON.parse(m.data); pend[d.id]?.(d); };
const send = (method, params = {}, sessionId) => new Promise((res, rej) => { const n = ++id;
  pend[n] = (d) => d.error ? rej(new Error(d.error.message)) : res(d.result); ws.send(JSON.stringify({ id: n, method, params, sessionId })); });
const tabs = async () => (await send("Target.getTargets")).targetInfos.filter((t) => t.type === "page");
async function attach(i) { const t = (await tabs())[i ?? 0] || die("no such tab");
  return (await send("Target.attachToTarget", { targetId: t.targetId, flatten: true })).sessionId; }
const run = async (s, js) => { const r = await send("Runtime.evaluate", { expression: js, returnByValue: true, awaitPromise: true }, s);
  if (r.exceptionDetails) die(r.exceptionDetails.exception?.description || "eval error"); return r.result.value; };

// Interactive elements, numbered; click/type address them by that number.
const SNAP = `(()=>{const q='a,button,input,textarea,select,[role=button],[role=link],[contenteditable=true]';
 window.__el=[...document.querySelectorAll(q)].filter(e=>e.offsetParent&&!e.disabled);
 return location.href+'\\n'+document.title+'\\n\\n'+window.__el.map((e,i)=>i+' '+e.tagName.toLowerCase()+' '+
 (e.innerText||e.value||e.placeholder||e.getAttribute('aria-label')||e.name||'').trim().replace(/\\s+/g,' ').slice(0,70)).join('\\n')+
 '\\n\\n--- text ---\\n'+document.body.innerText.slice(0,4000)})()`;

if (cmd === "tabs") (await tabs()).forEach((t, i) => console.log(i, t.title.slice(0, 50), t.url));
else if (cmd === "open") { await send("Target.createTarget", { url: a[0] }); console.log("opened"); }
else if (["snap", "click", "type", "eval", "shot"].includes(cmd)) {
  const s = await attach({ snap: a[0], click: a[1], type: a[2], eval: a[1], shot: a[1] }[cmd]);
  if (cmd === "snap") console.log(await run(s, SNAP));
  else if (cmd === "click") console.log(await run(s, `window.__el[${+a[0]}].click(),'clicked'`));
  else if (cmd === "type") console.log(await run(s, `(e=>{e.focus();e.value=${JSON.stringify(a[1])};
    e.dispatchEvent(new Event('input',{bubbles:true}));return 'typed'})(window.__el[${+a[0]}])`));
  else if (cmd === "eval") console.log(await run(s, a[0]));
  else { const r = await send("Page.captureScreenshot", { format: "png" }, s);
    fs.writeFileSync(a[0], Buffer.from(r.data, "base64")); console.log("saved", a[0]); }
} else die("usage: cdp.mjs tabs|open|snap|click|type|eval|shot");
process.exit(0);
