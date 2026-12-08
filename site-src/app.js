/* shaonishos mirror: Forgejo-style static viewer. Data comes from data.js, file text from repo/*.txt */
(function () {
  "use strict";
  var R = window.REPO;
  var app = document.getElementById("app");
  var T0 = performance.now();
  var BASE = "#/repo";

  /* ---------- helpers ---------- */
  function esc(s) { return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;"); }
  function enc(p) { return p.split("/").map(encodeURIComponent).join("/"); }
  function ago(ts) {
    var s = Math.max(0, Date.now() / 1000 - ts), m = s / 60, h = m / 60, d = h / 24;
    function p(n, u) { n = Math.floor(n); return n + " " + u + (n === 1 ? "" : "s") + " ago"; }
    if (s < 60) return "just now";
    if (m < 60) return p(m, "minute");
    if (h < 24) return p(h, "hour");
    if (d < 7) return p(d, "day");
    if (d < 30) return d < 14 ? "last week" : p(d / 7, "week");
    if (d < 365) return p(d / 30, "month");
    return p(d / 365, "year");
  }
  function fmtDate(ts) { return new Date(ts * 1000).toLocaleDateString("en-US", { year: "numeric", month: "short", day: "numeric" }); }
  function size(b) {
    if (b < 1024) return b + " B";
    if (b < 1048576) return (b / 1024).toFixed(1) + " KiB";
    return (b / 1048576).toFixed(b < 10485760 ? 1 : 0) + " MiB";
  }
  var P = {
    folder: "M1.5 3.5h4.5l1.5 1.5h7v7.5h-13z", file: "M3.5 1.5h6l3 3v10h-9zM9.5 1.5v3h3",
    clock: "M8 1.5a6.5 6.5 0 100 13 6.5 6.5 0 000-13zM8 4.5V8l2.5 1.5",
    branch: "M4 5v6M12 7q0 3-8 4M4 3.5m-1.5 0a1.5 1.5 0 103 0 1.5 1.5 0 10-3 0M4 12.5m-1.5 0a1.5 1.5 0 103 0 1.5 1.5 0 10-3 0M12 5.5m-1.5 0a1.5 1.5 0 103 0 1.5 1.5 0 10-3 0",
    tag: "M1.5 8.5l6-6h6v6l-6 6zM11 5h.01",
    db: "M2.5 4c0-1.1 2.5-2 5.5-2s5.5.9 5.5 2-2.5 2-5.5 2-5.5-.9-5.5-2zM2.5 4v8c0 1.1 2.5 2 5.5 2s5.5-.9 5.5-2V4M2.5 8c0 1.1 2.5 2 5.5 2s5.5-.9 5.5-2",
    rss: "M3 3a10 10 0 0110 10M3 7a6 6 0 016 6M3.5 12.5h.01",
    eye: "M1 8s2.5-5 7-5 7 5 7 5-2.5 5-7 5-7-5-7-5zM8 6a2 2 0 100 4 2 2 0 000-4z",
    copy: "M5.5 5.5h8v8h-8zM10.5 5.5v-3h-8v8h3",
    dl: "M8 2v8M4.5 7L8 10.5 11.5 7M2.5 13.5h11",
    pen: "M2 14l1-3.5 8-8 2.5 2.5-8 8z", trash: "M3 4.5h10M6 4.5V3h4v1.5M4.5 4.5l.7 9h5.6l.7-9",
    search: "M7 2.5a4.5 4.5 0 100 9 4.5 4.5 0 000-9zM10.5 10.5L14 14",
    repo: "M3 2.5h9v11H4.5A1.5 1.5 0 013 12zM3 12a1.5 1.5 0 011.5-1.5H12",
    cal: "M2.5 3.5h11v10h-11zM2.5 6.5h11M5 2v3M11 2v3", user: "M8 8a3 3 0 100-6 3 3 0 000 6zM2.5 14c0-3 2.5-4.5 5.5-4.5s5.5 1.5 5.5 4.5",
    pin: "M8 14.5s5-4.5 5-8a5 5 0 00-10 0c0 3.5 5 8 5 8zM8 5a1.5 1.5 0 100 3 1.5 1.5 0 000-3z",
    link: "M7 9a3 3 0 004 0l2-2a3 3 0 00-4-4l-1 1M9 7a3 3 0 00-4 0L3 9a3 3 0 004 4l1-1",
    act: "M1 8h3l2-5 3 10 2-5h4", glob: "M8 1.5a6.5 6.5 0 100 13 6.5 6.5 0 000-13zM1.5 8h13M8 1.5c2 2 2 11 0 13M8 1.5c-2 2-2 11 0 13",
    code: "M5.5 4L1.5 8l4 4M10.5 4l4 4-4 4", back: "M6 3L2 7l4 4M2 7h8a4 4 0 014 4v2", hist: "M2.5 8a5.5 5.5 0 105.5-5.5A5.5 5.5 0 004.4 3.9M2.5 2.5v2.5H5M8 5v3l2 1.5", chk: "M3 8.5l3 3 7-7", dots: "M3 8h.01M8 8h.01M13 8h.01"
  };
  function ic(n, cls) { return '<svg class="i ' + (cls || "") + '" viewBox="0 0 16 16"><path d="' + P[n] + '"' + (n === "dots" ? ' stroke-width="2.6"' : "") + "/></svg>"; }
  var NIXLOGO = (function () {
    var A = "M-4.5 -4L-13 -19-3 -36 6 -36-4 -19 1 -10z", B = "M7 -8L2 -17 13 -36 22 -36 13 -20 16 -14z", h = "";
    for (var i = 0; i < 6; i++) h += '<g transform="rotate(' + (i * 60) + ')" style="fill:var(' + (i % 2 ? "--pink" : "--teal") + ')"><path d="' + A + '"/><path d="' + B + '"/></g>';
    return '<svg viewBox="-42 -42 84 84">' + h + "</svg>";
  })();
  function repoIcon() { return '<span class="ricon">' + (R.icon ? '<img src="' + esc(R.icon) + '" alt="" style="width:100%;height:100%;object-fit:contain">' : NIXLOGO) + "</span>"; }
  function avatarSrc() {
    if (R.avatar) return R.avatar;
    return "data:image/svg+xml," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><rect width="100" height="100" fill="#f9f9f7"/><rect x="22" y="22" width="56" height="56" rx="8" transform="rotate(45 50 50)" fill="#a81f58"/><text x="50" y="62" font-family="monospace" font-size="34" font-weight="700" text-anchor="middle" fill="#f9f9f7">' + esc(R.owner.charAt(0)) + "</text></svg>");
  }
  var LOGO = '<svg viewBox="0 0 32 32"><rect x="5" y="5" width="22" height="22" rx="3" transform="rotate(45 16 16)" style="fill:var(--pink)"/><g fill="none" stroke-width="2" stroke-linecap="round" style="stroke:var(--bg)"><path d="M13 21V12M13 15.5c4 0 5-1.5 5-3.5"/></g><g style="fill:var(--bg)"><circle cx="13" cy="11" r="2"/><circle cx="13" cy="21.5" r="2"/><circle cx="18.5" cy="11" r="2"/></g></svg>';

  /* ---------- data ---------- */
  var files = {}, dirs = {}, allPaths = [];
  R.files.forEach(function (f) { files[f[0]] = { path: f[0], size: f[1], msg: f[2], ts: f[3], hash: f[4], pub: f[5] }; allPaths.push(f[0]); });
  R.dirs.forEach(function (d) { dirs[d[0]] = { msg: d[1], ts: d[2], hash: d[3] }; });
  var head = R.log[0] || ["", 0, R.author, ""];
  function ghTree(p) { return R.gh + "/tree/" + R.branch + (p ? "/" + enc(p) : ""); }

  function listDir(path) {
    var pre = path ? path + "/" : "", seen = {}, out = [];
    allPaths.forEach(function (p) {
      if (p.indexOf(pre) !== 0) return;
      var rest = p.slice(pre.length), i = rest.indexOf("/");
      if (i < 0) out.push({ name: rest, path: p, dir: false });
      else { var n = rest.slice(0, i); if (!seen[n]) { seen[n] = 1; out.push({ name: n, path: pre + n, dir: true }); } }
    });
    out.sort(function (a, b) { return a.dir !== b.dir ? (a.dir ? -1 : 1) : a.name.toLowerCase() < b.name.toLowerCase() ? -1 : 1; });
    return out;
  }

  /* ---------- languages ---------- */
  var LANG = {
    nix: ["Nix", "#7e7eff"], lua: ["Lua", "#3a3ae0"], sh: ["Shell", "#89e051"], bash: ["Shell", "#89e051"], zsh: ["Shell", "#89e051"],
    js: ["JavaScript", "#f1e05a"], css: ["CSS", "#7a4fb0"], html: ["HTML", "#e34c26"], md: ["Markdown", "#3b6fd6"],
    json: ["JSON", "#8a7f6a"], lock: ["JSON", "#8a7f6a"], toml: ["TOML", "#9c4221"], yaml: ["YAML", "#cb171e"], yml: ["YAML", "#cb171e"],
    conf: ["Config", "#b0a090"], py: ["Python", "#3572a5"], rs: ["Rust", "#dea584"], qml: ["QML", "#44a51c"], kdl: ["KDL", "#d9b44a"]
  };
  function ext(p) { var b = p.split("/").pop(); if (b.charAt(0) === ".") b = b.slice(1); var i = b.lastIndexOf("."); return i < 0 ? "" : b.slice(i + 1).toLowerCase(); }
  function langOf(p) { return LANG[ext(p)] || null; }
  function langStats() {
    var t = {}, total = 0;
    R.files.forEach(function (f) {
      if (/^docs\//.test(f[0])) return;
      var l = langOf(f[0]); if (!l) return;
      if (l[0] === "Markdown" || l[0] === "JSON") return; // like linguist: prose/data is not counted
      t[l[0]] = t[l[0]] || { name: l[0], color: l[1], b: 0 }; t[l[0]].b += f[1]; total += f[1];
    });
    var arr = Object.keys(t).map(function (k) { return t[k]; }).sort(function (a, b) { return b.b - a.b; });
    arr.forEach(function (x, i) { x.pct = total ? (x.b * 100 / total) : 0; x.color = ["var(--teal)", "var(--pink)", "var(--ink)"][i % 3]; });
    return arr;
  }
  var LS = langStats();
  function pct(p) { return p > 0 && p < 0.1 ? "<0.1%" : p.toFixed(1) + "%"; }

  /* ---------- syntax highlighting ---------- */
  var KW = {
    nix: "let|in|if|then|else|with|rec|inherit|import|assert|or|true|false|null",
    sh: "if|then|else|elif|fi|for|in|do|done|case|esac|while|function|local|export|set|return|exit|echo|cd|mkdir|rm|cp|true|false",
    lua: "local|function|end|if|then|else|elseif|for|while|do|return|nil|true|false|and|or|not|in|require",
    js: "const|let|var|function|return|if|else|for|while|new|class|import|export|from|await|async|null|true|false|typeof|switch|case|break|default|try|catch|throw",
    json: "true|false|null", toml: "true|false", yaml: "true|false|null", conf: "true|false|yes|no"
  };
  var BI = { nix: "lib|pkgs|config|options|builtins|mkOption|mkIf|mkDefault|mkForce|mkEnableOption|types|fetchurl|callPackage" };
  function rule(l) {
    var k = KW[l], b = BI[l];
    var num = "\\b\\d+(?:\\.\\d+)?\\b";
    var cm, st;
    if (l === "nix") { cm = "#[^\\n]*|\\/\\*[\\s\\S]*?\\*\\/"; st = "''[\\s\\S]*?''(?!')|\"(?:[^\"\\\\]|\\\\.)*\""; }
    else if (l === "sh" || l === "toml" || l === "yaml" || l === "conf") { cm = "#[^\\n]*"; st = "\"(?:[^\"\\\\]|\\\\.)*\"|'[^'\\n]*'"; }
    else if (l === "lua") { cm = "--\\[\\[[\\s\\S]*?\\]\\]|--[^\\n]*"; st = "\"(?:[^\"\\\\\\n]|\\\\.)*\"|'(?:[^'\\\\\\n]|\\\\.)*'|\\[\\[[\\s\\S]*?\\]\\]"; }
    else if (l === "js") { cm = "\\/\\/[^\\n]*|\\/\\*[\\s\\S]*?\\*\\/"; st = "\"(?:[^\"\\\\\\n]|\\\\.)*\"|'(?:[^'\\\\\\n]|\\\\.)*'|`(?:[^`\\\\]|\\\\.)*`"; }
    else if (l === "css") { cm = "\\/\\*[\\s\\S]*?\\*\\/"; st = "\"[^\"\\n]*\"|'[^'\\n]*'"; }
    else if (l === "html") { cm = "<!--[\\s\\S]*?-->"; st = "\"[^\"\\n]*\""; }
    else if (l === "json") { cm = "(?!)"; st = "\"(?:[^\"\\\\\\n]|\\\\.)*\""; }
    else return null;
    var src = "(" + cm + ")|(" + st + ")|(" + num + ")|(" + (k ? "\\b(?:" + k + ")\\b" : "(?!)") + ")|(" + (b ? "\\b(?:" + b + ")\\b" : "(?!)") + ")";
    return new RegExp(src, "g");
  }
  function langKey(p) {
    var e = ext(p), base = p.split("/").pop();
    if (e === "nix") return "nix"; if (e === "lua") return "lua"; if (e === "js") return "js"; if (e === "css") return "css";
    if (e === "html") return "html"; if (e === "json" || e === "lock") return "json"; if (e === "toml") return "toml";
    if (e === "yaml" || e === "yml") return "yaml"; if (e === "sh" || e === "bash" || e === "zsh" || base === "justfile") return "sh";
    if (e === "conf" || base === ".gitignore") return "conf";
    return "";
  }
  function highlight(text, l) {
    var re = l && rule(l), CL = ["c", "s", "n", "k", "b"];
    if (!re) return text.split("\n").map(esc);
    var out = "", last = 0, m;
    function wrap(s, cls) { return s.split("\n").map(function (x) { return x ? '<span class="tk-' + cls + '">' + esc(x) + "</span>" : ""; }).join("\n"); }
    re.lastIndex = 0;
    while ((m = re.exec(text))) {
      if (m[0] === "") { re.lastIndex++; continue; }
      out += esc(text.slice(last, m.index));
      var g = 1; while (g <= 5 && m[g] === undefined) g++;
      out += wrap(m[0], CL[g - 1]); last = m.index + m[0].length;
    }
    out += esc(text.slice(last));
    return out.split("\n");
  }

  /* ---------- markdown (small) ---------- */
  function inline(s) {
    s = esc(s);
    s = s.replace(/`([^`]+)`/g, "<code>$1</code>");
    s = s.replace(/\*\*([^*]+)\*\*/g, "<b>$1</b>").replace(/(^|[\s(])\*([^*\n]+)\*/g, "$1<i>$2</i>");
    s = s.replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, function (_, t, u) { return /^(https?:|#|mailto:)/.test(u) ? '<a href="' + u + '">' + t + "</a>" : t; });
    return s;
  }
  function md(src) {
    var lines = src.replace(/\r/g, "").split("\n"), h = "", i = 0, list = null;
    function closeList() { if (list) { h += "</" + list + ">"; list = null; } }
    while (i < lines.length) {
      var L = lines[i], m;
      if (/^```/.test(L)) { closeList(); var buf = []; i++; while (i < lines.length && !/^```/.test(lines[i])) buf.push(lines[i++]); i++; h += "<pre><code>" + esc(buf.join("\n")) + "</code></pre>"; continue; }
      if ((m = /^(#{1,6})\s+(.*)$/.exec(L))) { closeList(); var n = Math.min(m[1].length, 3); h += "<h" + n + ">" + inline(m[2]) + "</h" + n + ">"; i++; continue; }
      if ((m = /^\s*[-*]\s+(.*)$/.exec(L))) { if (list !== "ul") { closeList(); h += "<ul>"; list = "ul"; } h += "<li>" + inline(m[1]) + "</li>"; i++; continue; }
      if ((m = /^\s*\d+\.\s+(.*)$/.exec(L))) { if (list !== "ol") { closeList(); h += "<ol>"; list = "ol"; } h += "<li>" + inline(m[1]) + "</li>"; i++; continue; }
      if (/^>\s?/.test(L)) { closeList(); h += "<blockquote>" + inline(L.replace(/^>\s?/, "")) + "</blockquote>"; i++; continue; }
      if (!L.trim()) { closeList(); i++; continue; }
      closeList(); var para = [L]; i++;
      while (i < lines.length && lines[i].trim() && !/^(#|```|\s*[-*]\s|\s*\d+\.\s|>)/.test(lines[i])) para.push(lines[i++]);
      h += "<p>" + inline(para.join(" ")) + "</p>";
    }
    closeList(); return h;
  }

  /* ---------- fetch cache ---------- */
  var cache = {};
  function getText(path) {
    var f = files[path]; if (!f) return Promise.reject(new Error("not found"));
    if (cache[path] !== undefined) return Promise.resolve(cache[path]);
    return fetch("repo/" + enc(f.pub) + "?v=" + R.head + "-" + R.built).then(function (r) { if (!r.ok) throw new Error(r.status); return r.text(); }).then(function (t) { cache[path] = t; return t; });
  }

  /* ---------- shared UI pieces ---------- */
  function topbar(kind) {
    var tabs;
    if (kind === "profile") {
      tabs = '<a class="tab on" href="#/">' + ic("repo") + ' Repositories <span class="count">1</span></a>' +
        '<span class="tab dis" title="not part of the static mirror">' + ic("act") + " Projects</span>" +
        '<span class="tab dis" title="not part of the static mirror">' + ic("db") + " Packages</span>" +
        '<a class="tab" href="#/activity">' + ic("rss") + " Public activity</a>" +
        '<a class="tab" href="' + esc(R.gh) + '" title="open on GitHub">' + ic("dots") + "</a>";
    } else {
      tabs = '<a class="tab ' + (kind === "code" ? "on" : "") + '" href="' + BASE + '">' + ic("code") + ' Code</a>' +
        '<a class="tab ' + (kind === "activity" ? "on" : "") + '" href="' + BASE + '/activity">' + ic("act") + " Activity</a>";
    }
    return '<header class="nav"><a class="logo" href="#/" title="home">' + LOGO + '</a><nav class="tabs">' + tabs + "</nav></header>";
  }
  function footer() {
    return '<footer class="foot"><div><b>Static mirror of ' + esc(R.owner) + "/" + esc(R.name) + "</b>Commit: " + esc(R.head) + " &nbsp; Page: <span id=\"pt\">0</span>ms &nbsp; Built: " + fmtDate(R.built) + "</div>" +
      '<div>' + ic("glob") + ' English<a href="' + BASE + '/blob/LICENSE">Licenses</a><a href="data.js">API</a><a href="' + esc(R.gh) + '">GitHub</a><span class="ok">[ ready ]</span></div></footer>';
  }
  function repoHead(full) {
    var topics = R.topics.map(function (t) { return '<span class="topic">' + esc(t) + "</span>"; }).join("");
    return '<div class="box repo-head"><span class="ttl">' + repoIcon() + ' <a href="#/">' + esc(R.owner) + '</a> / <a href="' + BASE + '"><b>' + esc(R.name) + "</b></a></span><span class=\"sp\"></span>" +
      '<a class="btn br" href="' + esc(R.gh) + '/commits/' + esc(R.branch) + '.atom" title="commit feed">' + ic("rss") + "</a>" +
      '<a class="btn br" href="' + esc(R.gh) + '" title="watch on GitHub">' + ic("eye") + " Watch</a></div>" +
      (full ? '<div class="desc">' + esc(R.desc) + "</div>" + (topics ? '<div class="topics">' + topics + "</div>" : "") : '<div style="height:2px"></div>');
  }
  function statsBox() {
    var bar = LS.map(function (l) { return '<i style="width:' + l.pct + "%;background:" + l.color + '" title="' + esc(l.name) + " " + pct(l.pct) + '"></i>'; }).join("");
    var legend = LS.map(function (l) { return '<span class="lg"><i style="background:' + l.color + '"></i><b>' + esc(l.name) + "</b> " + pct(l.pct) + "</span>"; }).join("");
    var cs = R.contrib || [];
    var contribs = cs.length ? '<div class="contribs"><b>Contributors<span class="count">' + cs.length + "</span></b>" + cs.map(function (x) {
      var av = x[0] === R.author && R.avatar ? '<img class="av" src="' + esc(R.avatar) + '" alt="">' : '<span class="av">' + esc(x[0].charAt(0).toUpperCase()) + "</span>";
      return '<span class="ct">' + av + '<span class="cn">' + esc(x[0]) + '</span><span class="cc">' + x[1] + " commit" + (x[1] === 1 ? "" : "s") + "</span></span>";
    }).join("") + "</div>" : "";
    return '<div class="box stats"><div class="row"><span>' + ic("clock") + " " + R.commits + " commit" + (R.commits === 1 ? "" : "s") + "</span><span>" + ic("branch") + " " + R.branches + " branch" + (R.branches === 1 ? "" : "es") +
      "</span><span>" + ic("tag") + " " + R.tags + " tags</span><span>" + ic("db") + " " + size(R.size) + '</span></div><div class="langbar">' + bar + "</div>" + '<div class="langleg">' + legend + "</div>" + contribs + "</div>";
  }
  function branchMenu() {
    return '<div class="menuwrap"><button class="btn br" data-menu="bm">' + ic("branch") + " " + esc(R.branch) + ' &#9662;</button><div class="menu" id="bm"><div class="hd">Branches</div><div class="it">' + ic("chk") + " " + esc(R.branch) + "</div></div></div>";
  }
  function cloneBox() {
    var url = R.gh + ".git";
    return '<div class="clone"><span class="proto">HTTPS</span><input id="cu" readonly value="' + esc(url) + '"><button class="btn icon" id="ccu" title="copy">' + ic("copy") + "</button>" +
      '<div class="menuwrap"><button class="btn icon" data-menu="cm" title="more">' + ic("dots") + '</button><div class="menu right" id="cm"><a href="' + esc(R.gh) + '/archive/refs/heads/' + esc(R.branch) + '.zip">' + ic("dl") + ' Download ZIP</a><a href="' + esc(R.gh) + '">' + ic("link") + ' Open on GitHub</a></div></div></div>';
  }
  function searchBox(q, mode) {
    return '<form class="search" id="sf"><input id="sq" placeholder="Search code..." value="' + esc(q || "") + '"><select id="sm"><option value="exact"' + (mode !== "fuzzy" ? " selected" : "") + '>Exact</option><option value="fuzzy"' + (mode === "fuzzy" ? " selected" : "") + ">Fuzzy</option></select><button type=\"submit\" title=\"search\">" + ic("search") + "</button></form>";
  }
  function commitRow(meta) {
    return '<div class="crow">' + avImg() + '<span class="au">' + esc(R.author) + '</span><a class="sha" href="' + esc(R.gh) + "/commit/" + esc(meta.hash) + '">' + esc(meta.hash) + '</a><span class="msg"><a href="' + esc(R.gh) + "/commit/" + esc(meta.hash) + '">' + esc(meta.msg) + '</a></span><span class="when">' + ago(meta.ts) + "</span></div>";
  }
  function avImg() { return R.avatar ? '<img class="av" src="' + esc(R.avatar) + '" alt="">' : '<span class="av">' + esc((R.author || "?").charAt(0).toUpperCase()) + "</span>"; }
  function headMeta() { return { hash: head[0], msg: head[3], ts: head[1] }; }

  function wire() {
    var pt = document.getElementById("pt"); if (pt) pt.textContent = Math.max(1, Math.round(performance.now() - T0));
    Array.prototype.forEach.call(document.querySelectorAll("[data-menu]"), function (b) {
      b.addEventListener("click", function (e) { e.stopPropagation(); var m = document.getElementById(b.getAttribute("data-menu")); var was = m.classList.contains("open"); closeMenus(); if (!was) m.classList.add("open"); });
    });
    var c = document.getElementById("ccu");
    if (c) c.addEventListener("click", function () { var v = document.getElementById("cu"); v.select(); copy(v.value); });
    var sf = document.getElementById("sf");
    if (sf) sf.addEventListener("submit", function (e) {
      e.preventDefault(); var q = document.getElementById("sq").value.trim(); if (!q) return;
      location.hash = BASE + "/search/" + document.getElementById("sm").value + "/" + encodeURIComponent(q);
    });
  }
  function closeMenus() { Array.prototype.forEach.call(document.querySelectorAll(".menu.open"), function (m) { m.classList.remove("open"); }); }
  document.addEventListener("click", closeMenus);
  function copy(t) { if (navigator.clipboard) navigator.clipboard.writeText(t).catch(function () {}); }
  function render(kind, html) { app.innerHTML = topbar(kind) + '<div class="wrap">' + html + "</div>" + footer(); window.scrollTo(0, 0); wire(); }

  /* ---------- views ---------- */
  function viewProfile() {
    var lang = LS[0];
    var av = avatarSrc();
    var side = '<aside class="side"><img class="avatar" src="' + av + '" alt=""><div class="nm">' + esc(R.owner) + '</div><div class="un"><a href="' + BASE + '">' + esc(R.name) + '</a></div><div class="box"><ul>' +
      "<li>" + ic("user") + " NixOS user</li><li>" + ic("pin") + " /etc/nixos</li><li>" + ic("link") + ' <a href="' + esc("https://github.com/" + R.owner) + '">github.com/' + esc(R.owner) + "</a></li><li>" + ic("cal") + " First commit " + fmtDate(R.first) + "</li></ul></div></aside>";
    var topics = R.topics.map(function (t) { return '<span class="topic">' + esc(t) + "</span>"; }).join("");
    var main = '<section><div class="rtools"><form class="s" id="rf"><input id="rq" placeholder="Search repos..."><button type="submit">' + ic("search") + '</button></form><span class="fl">Filter &#9662;</span><span class="fl">Sort &#9662;</span></div><div id="rl">' +
      '<div class="ritem">' + repoIcon() + '<div class="main"><div class="rn"><a href="' + BASE + '">' + esc(R.name) + '</a></div><div>' + esc(R.desc) + '</div><div class="topics" style="margin:6px 0">' + topics + '</div><div class="muted">Updated ' + ago(head[1]) + "</div></div>" +
      (lang ? '<div class="lang"><i style="background:' + lang.color + '"></i>' + esc(lang.name) + "</div>" : "") + "</div></div></section>";
    render("profile", '<div class="prof">' + side + main + "</div>");
    var rf = document.getElementById("rf");
    rf.addEventListener("submit", function (e) { e.preventDefault(); });
    document.getElementById("rq").addEventListener("input", function (e) {
      var ok = (R.name + " " + R.desc).toLowerCase().indexOf(e.target.value.toLowerCase()) >= 0;
      document.getElementById("rl").firstChild.style.display = ok ? "" : "none";
    });
  }

  function viewTree(path) {
    var entries = listDir(path);
    if (path && !entries.length) return viewMissing(path);
    var rows = entries.map(function (e) {
      var m = e.dir ? dirs[e.path] : files[e.path]; m = m || { msg: "", ts: head[1], hash: head[0] };
      var href = BASE + (e.dir ? "/tree/" : "/blob/") + enc(e.path);
      return '<div class="frow"><span class="nm">' + (e.dir ? ic("folder", "f dir") : ic("file", "file")) + ' <a href="' + href + '">' + esc(e.name) + '</a></span><span class="cm"><a href="' + esc(R.gh) + "/commit/" + esc(m.hash) + '">' + esc(m.msg) + '</a></span><span class="tm">' + ago(m.ts) + "</span></div>";
    }).join("");
    var cm = path ? (dirs[path] ? { hash: dirs[path].hash, msg: dirs[path].msg, ts: dirs[path].ts } : headMeta()) : headMeta();
    var crumbs = path ? crumbHtml(path, false) : "";
    var readmePath = (path ? path + "/" : "") + "README.md";
    var hasReadme = !!files[readmePath];
    var rowsHtml = '<div class="ftable">' + (path ? '<div class="frow"><span class="nm">' + ic("back") + ' <a href="' + (path.indexOf("/") < 0 ? BASE : BASE + "/tree/" + enc(path.slice(0, path.lastIndexOf("/")))) + '">..</a></span></div>' : "") + rows + "</div>";
    var readmeHtml = hasReadme ? '<div style="height:14px"></div><div class="panel-h">' + ic("repo") + ' README.md<span class="sp"></span><button class="btn br" id="esc" title="toggle raw">Escape</button></div><div class="md" id="rd">loading…</div>' : "";
    var html;
    if (!path) {
      html = repoHead(true) + statsBox() +
        '<div class="toolbar">' + branchMenu() + '<a class="btn br" href="' + BASE + '/find">Find a file</a><span class="sp"></span>' + cloneBox() + "</div>" + searchBox() +
        commitRow(cm) + rowsHtml + readmeHtml;
    } else {
      var extra = '<span class="sp"></span><a class="btn" href="' + esc(R.gh) + "/commits/" + esc(R.branch) + "/" + enc(path) + '">' + ic("hist") + ' History</a>' +
        '<div class="menuwrap"><button class="btn" data-menu="dm" title="more">' + ic("dots") + '</button><div class="menu right" id="dm"><a href="' + BASE + '/find">' + ic("search") + ' Find a file</a><a href="' + esc(R.gh) + '/archive/refs/heads/' + esc(R.branch) + '.zip">' + ic("dl") + ' Download ZIP</a><a href="' + esc(ghTree(path)) + '">' + ic("link") + " Open on GitHub</a></div></div>";
      html = repoHead(false) + crumbHtml(path, false, extra) + searchBox() + commitRow(cm) + rowsHtml + readmeHtml;
    }
    render("code", html);
    if (hasReadme) getText(readmePath).then(function (t) {
      var el = document.getElementById("rd"); if (!el) return; var raw = false;
      el.innerHTML = md(t);
      document.getElementById("esc").addEventListener("click", function () { raw = !raw; el.innerHTML = raw ? "<pre><code>" + esc(t) + "</code></pre>" : md(t); });
    }).catch(function () { var el = document.getElementById("rd"); if (el) el.textContent = "Could not load README."; });
  }
  function crumbHtml(path, isFile, extra) {
    var parts = path.split("/"), acc = "", h = '<div class="crumbs">' + branchMenu() + ' <a href="' + BASE + '">' + esc(R.name) + "</a>";
    parts.forEach(function (p, i) {
      acc += (i ? "/" : "") + p; h += '<span class="sl">/</span>';
      if (i === parts.length - 1) h += '<span class="cur">' + esc(p) + "</span>" + (isFile ? ' <button class="btn icon" id="cpath" title="copy path">' + ic("copy") + "</button>" : "");
      else h += '<a href="' + BASE + "/tree/" + enc(acc) + '">' + esc(p) + "</a>";
    });
    return h + (extra || "") + "</div>";
  }

  function viewBlob(path, line) {
    var f = files[path]; if (!f) return viewMissing(path);
    var html = repoHead() + crumbHtml(path, true) + commitRow(f) +
      '<div class="fhead"><span class="info"><span id="nl">…</span><span>' + size(f.size) + "</span><span>" + esc((langOf(path) || [ext(path) || "text"])[0]) + '</span></span><div class="grp">' +
      '<a class="btn br" href="repo/' + enc(f.pub) + '" target="_blank" rel="noopener">Raw</a>' +
      '<a class="btn br" href="' + esc(R.gh) + "/blob/" + esc(f.hash) + "/" + enc(path) + '" title="permanent link on GitHub">Permalink</a>' +
      '<a class="btn br" href="' + esc(R.gh) + "/blame/" + esc(R.branch) + "/" + enc(path) + '">Blame</a>' +
      '<a class="btn br" href="' + esc(R.gh) + "/commits/" + esc(R.branch) + "/" + enc(path) + '">History</a></div>' +
      '<a class="btn icon" href="repo/' + enc(f.pub) + '" download="' + esc(path.split("/").pop()) + '" title="download">' + ic("dl") + '</a><button class="btn icon" id="cf" title="copy file contents">' + ic("copy") + '</button>' +
      '<a class="btn icon" href="' + esc(R.gh) + "/commits/" + esc(R.branch) + "/" + enc(path) + '.atom" title="file feed">' + ic("rss") + '</a><a class="btn icon" href="' + esc(R.gh) + "/edit/" + esc(R.branch) + "/" + enc(path) + '" title="edit on GitHub">' + ic("pen") + '</a><span class="btn icon dis" title="read-only mirror">' + ic("trash") + "</span></div>" +
      '<div class="code" id="cd"><div class="empty">loading…</div></div>';
    render("code", html);
    var cp = document.getElementById("cpath"); if (cp) cp.addEventListener("click", function () { copy(path); });
    getText(path).then(function (t) {
      var lines = highlight(t, langKey(path)), n = t.length && t.charAt(t.length - 1) === "\n" ? lines.length - 1 : lines.length;
      if (!t.length) n = 0;
      var rows = "";
      for (var i = 0; i < n; i++) rows += '<tr id="L' + (i + 1) + '"' + (line === i + 1 ? ' class="hl"' : "") + '><td class="ln"><a href="' + BASE + "/blob/" + enc(path) + "#L" + (i + 1) + '" data-ln="' + (i + 1) + '">' + (i + 1) + '</a></td><td class="cd">' + (lines[i] || "") + "</td></tr>";
      var el = document.getElementById("cd"); if (!el) return;
      el.innerHTML = n ? "<table>" + rows + "</table>" : '<div class="empty">Empty file</div>';
      document.getElementById("nl").textContent = n + " line" + (n === 1 ? "" : "s");
      document.getElementById("cf").addEventListener("click", function () { copy(t); });
      if (line) { var r = document.getElementById("L" + line); if (r) r.scrollIntoView({ block: "center" }); }
    }).catch(function () { var el = document.getElementById("cd"); if (el) el.innerHTML = '<div class="empty">Could not load this file.</div>'; });
  }

  function viewFind() {
    var html = repoHead() + '<div class="crumbs"><a href="' + BASE + '">' + esc(R.name) + '</a><span class="sl">/</span><span class="cur">Find a file</span></div><div class="find"><input id="fq" placeholder="Find a file..." autofocus><div class="ftable" id="fl"></div></div>';
    render("code", html);
    var q = document.getElementById("fq"), fl = document.getElementById("fl");
    function fuzzy(s, k) { s = s.toLowerCase(); var i = 0; for (var j = 0; j < s.length && i < k.length; j++) if (s[j] === k[i]) i++; return i === k.length; }
    function draw() {
      var k = q.value.toLowerCase().replace(/\s+/g, ""), hits = allPaths.filter(function (p) { return !k || fuzzy(p, k); }).slice(0, 200);
      fl.innerHTML = hits.length ? hits.map(function (p) { return '<div class="frow"><span class="nm">' + ic("file", "file") + ' <a href="' + BASE + "/blob/" + enc(p) + '">' + esc(p) + "</a></span></div>"; }).join("") : '<div class="empty">No files match.</div>';
    }
    q.addEventListener("input", draw); draw(); q.focus();
  }

  function viewSearch(mode, q) {
    var html = repoHead() + '<div class="toolbar">' + branchMenu() + '<a class="btn br" href="' + BASE + '/find">Find a file</a><span class="sp"></span>' + cloneBox() + "</div>" + searchBox(q, mode) + '<div id="sr"><div class="empty">searching…</div></div>';
    render("code", html);
    Promise.all(allPaths.map(function (p) { return getText(p).then(function (t) { return [p, t]; }).catch(function () { return [p, ""]; }); })).then(function (all) {
      var ql = q.toLowerCase(), out = "", total = 0, nf = 0;
      function match(line) {
        if (mode === "fuzzy") { var s = line.toLowerCase(), i = 0; for (var j = 0; j < s.length && i < ql.length; j++) if (s[j] === ql[i]) i++; return i === ql.length; }
        return line.toLowerCase().indexOf(ql) >= 0;
      }
      all.forEach(function (pt) {
        var ls = pt[1].split("\n"), hits = [];
        ls.forEach(function (l, i) { if (hits.length < 8 && l.length < 400 && match(l)) hits.push([i + 1, l]); });
        if (!hits.length) return; nf++; total += hits.length;
        out += '<div class="res"><div class="rh">' + ic("file", "file") + ' <a href="' + BASE + "/blob/" + enc(pt[0]) + '">' + esc(pt[0]) + "</a></div>" + hits.map(function (h) {
          var l = esc(h[1]); if (mode !== "fuzzy") { var i = h[1].toLowerCase().indexOf(ql); l = esc(h[1].slice(0, i)) + "<mark>" + esc(h[1].slice(i, i + ql.length)) + "</mark>" + esc(h[1].slice(i + ql.length)); }
          return '<div class="rl"><a class="n" href="' + BASE + "/blob/" + enc(pt[0]) + "#L" + h[0] + '" data-line="' + h[0] + '">' + h[0] + "</a><span>" + l + "</span></div>";
        }).join("") + "</div>";
      });
      var el = document.getElementById("sr"); if (!el) return;
      el.innerHTML = (nf ? '<p class="muted">' + total + " result" + (total === 1 ? "" : "s") + " in " + nf + " file" + (nf === 1 ? "" : "s") + "</p>" + out : '<div class="empty box">No results matched.</div>');
    });
  }

  function viewActivity(kind) {
    var byDay = {}, order = [], perDay = {};
    R.log.forEach(function (c) { var d = new Date(c[1] * 1000).toDateString(); if (!byDay[d]) { byDay[d] = []; order.push(d); } byDay[d].push(c); });
    var authors = {}; R.log.forEach(function (c) { authors[c[2]] = 1; });
    var nc = (R.contrib && R.contrib.length) || Object.keys(authors).length;
    var days = order.slice().reverse().slice(-60), max = 1;
    days.forEach(function (d) { perDay[d] = byDay[d].length; max = Math.max(max, byDay[d].length); });
    var bars = days.map(function (d) { return '<i style="height:' + Math.max(6, perDay[d] / max * 100) + '%" title="' + esc(d) + ": " + perDay[d] + ' commits"></i>'; }).join("");
    var list = order.map(function (d) {
      return '<div class="dayh">' + esc(d) + "</div>" + byDay[d].map(function (c) {
        return '<div class="crow l"><span class="av">' + esc(c[2].charAt(0).toUpperCase()) + '</span><span class="au">' + esc(c[2]) + '</span><a class="sha" href="' + esc(R.gh) + "/commit/" + esc(c[0]) + '">' + esc(c[0]) + '</a><span class="msg"><a href="' + esc(R.gh) + "/commit/" + esc(c[0]) + '">' + esc(c[3]) + '</a></span><span class="when">' + ago(c[1]) + "</span></div>";
      }).join("");
    }).join("");
    var html = (kind === "code" ? repoHead() : "") +
      '<div class="cards"><div class="box card"><b>' + R.commits + "</b>commits on " + esc(R.branch) + '</div><div class="box card"><b>' + nc + "</b>contributor" + (nc === 1 ? "" : "s") + '</div><div class="box card"><b>' + R.files.length + "</b>files mirrored</div><div class=\"box card\"><b>" + order.length + "</b>active days (last " + R.log.length + " commits)</div></div>" +
      '<div class="box"><div class="hbars">' + bars + "</div></div>" + list;
    render(kind === "code" ? "activity" : "profile", html);
  }

  function viewMissing(p) { render("code", repoHead() + '<div class="box empty">Nothing at <code>' + esc(p) + '</code> in this mirror. <a href="' + BASE + '">Back to ' + esc(R.name) + "</a></div>"); }

  /* ---------- router ---------- */
  function route() {
    T0 = performance.now(); closeMenus();
    var h = decodeURIComponent(location.hash.replace(/^#/, "") || "/"), line = 0, m;
    if ((m = /^(.*?)#L(\d+)$/.exec(h))) { h = m[1]; line = +m[2]; }
    var raw = location.hash.replace(/^#/, ""), lm = /#L(\d+)$/.exec(raw); if (lm) { line = +lm[1]; h = decodeURIComponent(raw.replace(/#L\d+$/, "")); }
    if (h === "/" || h === "") return viewProfile();
    if (h === "/activity") return viewActivity("profile");
    if (h === "/repo/activity") return viewActivity("code");
    if (h === "/repo/find") return viewFind();
    if ((m = /^\/repo\/search\/(exact|fuzzy)\/(.+)$/.exec(h))) return viewSearch(m[1], m[2]);
    if ((m = /^\/repo\/tree\/(.+)$/.exec(h))) return viewTree(m[1].replace(/\/$/, ""));
    if ((m = /^\/repo\/blob\/(.+)$/.exec(h))) return viewBlob(m[1], line);
    return viewTree("");
  }
  window.addEventListener("hashchange", function () {
    // a #L12 jump inside an open file should not rebuild the page
    var m = /#L(\d+)$/.exec(location.hash);
    if (m && document.getElementById("L" + m[1]) && !document.querySelector(".code .empty")) {
      Array.prototype.forEach.call(document.querySelectorAll("tr.hl"), function (r) { r.classList.remove("hl"); });
      var r = document.getElementById("L" + m[1]); r.classList.add("hl"); r.scrollIntoView({ block: "center" }); return;
    }
    route();
  });
  route();
})();
