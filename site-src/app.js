(function () {
  "use strict";

  var data = null;
  var fileMap = new Map();

  function $(id) { return document.getElementById(id); }
  function el(tag, cls, text) {
    var e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text !== undefined) e.textContent = text;
    return e;
  }
  function fmtSize(n) {
    if (n < 1024) return n + " B";
    if (n < 1048576) return (n / 1024).toFixed(1) + " KiB";
    return (n / 1048576).toFixed(1) + " MiB";
  }
  function href(path) {
    return "#/" + path.split("/").filter(Boolean).map(encodeURIComponent).join("/");
  }
  function currentPath() {
    var h = location.hash.replace(/^#\/?/, "");
    try { h = decodeURIComponent(h); } catch (e) { /* keep raw */ }
    return h.replace(/\/+$/, "");
  }
  function clear(node) { while (node.firstChild) node.removeChild(node.firstChild); }

  function crumbs(path, isFile) {
    var box = $("crumbs");
    clear(box);
    var root = el("a", null, "shaonishos");
    root.href = "#/";
    box.appendChild(root);
    var parts = path ? path.split("/") : [];
    var acc = "";
    parts.forEach(function (p, i) {
      acc = acc ? acc + "/" + p : p;
      box.appendChild(document.createTextNode(" / "));
      if (i === parts.length - 1 && isFile) {
        box.appendChild(el("span", null, p));
      } else {
        var a = el("a", null, p);
        a.href = href(acc);
        box.appendChild(a);
      }
    });
  }

  function listing(rows) {
    var table = el("table", "list");
    rows.forEach(function (r) {
      var tr = el("tr", r.dir ? "dir" : "file");
      var name = el("td");
      var a = el("a", null, (r.dir ? "\u25B8 " : "\u00B7 ") + r.name + (r.dir ? "/" : ""));
      a.href = href(r.path);
      name.appendChild(a);
      tr.appendChild(name);
      tr.appendChild(el("td", "size", r.dir ? "" : fmtSize(r.size)));
      table.appendChild(tr);
    });
    return table;
  }

  function showDir(path) {
    crumbs(path, false);
    var panel = $("panel");
    clear(panel);
    var prefix = path ? path + "/" : "";
    var seen = new Map();
    data.files.forEach(function (f) {
      if (f.path.indexOf(prefix) !== 0) return;
      var rest = f.path.slice(prefix.length);
      var i = rest.indexOf("/");
      if (i === -1) {
        seen.set(rest, { name: rest, path: f.path, dir: false, size: f.size });
      } else {
        var d = rest.slice(0, i);
        if (!seen.has(d)) seen.set(d, { name: d, path: prefix + d, dir: true, size: 0 });
      }
    });
    if (seen.size === 0) {
      panel.appendChild(el("p", "note", "Nothing here."));
      return;
    }
    var rows = Array.from(seen.values()).sort(function (a, b) {
      if (a.dir !== b.dir) return a.dir ? -1 : 1;
      return a.name < b.name ? -1 : a.name > b.name ? 1 : 0;
    });
    panel.appendChild(listing(rows));

    var readme = fileMap.get(prefix + "README.md");
    if (readme && !readme.bin) {
      fetch("repo/" + readme.path + ".txt").then(function (r) { return r.text(); }).then(function (t) {
        var box = el("section", "readme");
        box.appendChild(el("h2", null, "README.md"));
        box.appendChild(el("pre", null, t));
        panel.appendChild(box);
      });
    }
  }

  function showFile(path) {
    crumbs(path, true);
    var f = fileMap.get(path);
    var panel = $("panel");
    clear(panel);
    var view = el("section", "fileview");
    var bar = el("div", "filebar");
    var meta = el("span", "meta", fmtSize(f.size));
    bar.appendChild(meta);
    var tools = el("span");
    if (!f.bin) {
      var raw = el("a", "btn", "Raw");
      raw.href = "repo/" + path + ".txt";
      tools.appendChild(raw);
      tools.appendChild(document.createTextNode(" "));
    }
    var gh = el("a", "btn", "GitHub");
    gh.href = data.repo + "/blob/main/" + path;
    gh.rel = "noopener";
    tools.appendChild(gh);
    bar.appendChild(tools);
    view.appendChild(bar);
    panel.appendChild(view);

    if (f.bin) {
      view.appendChild(el("p", "note", "Binary file, not shown here."));
      return;
    }
    if (f.size === 0) {
      view.appendChild(el("p", "note", "Empty file."));
      return;
    }
    view.appendChild(el("p", "note", "Loading..."));
    fetch("repo/" + path + ".txt").then(function (r) {
      if (!r.ok) throw new Error("HTTP " + r.status);
      return r.text();
    }).then(function (text) {
      view.removeChild(view.lastChild);
      var lines = text.split("\n");
      if (lines.length && lines[lines.length - 1] === "") lines.pop();
      meta.textContent = fmtSize(f.size) + " \u00B7 " + lines.length + " lines";
      var wrap = el("div", "code");
      var nums = [];
      for (var i = 1; i <= lines.length; i++) nums.push(i);
      wrap.appendChild(el("pre", "ln", nums.join("\n")));
      wrap.appendChild(el("pre", "src", lines.join("\n")));
      view.appendChild(wrap);
    }).catch(function (e) {
      view.removeChild(view.lastChild);
      view.appendChild(el("p", "note", "Could not load this file (" + e.message + ")."));
    });
  }

  function showSearch(q) {
    crumbs("", false);
    var panel = $("panel");
    clear(panel);
    var needle = q.toLowerCase();
    var hits = data.files.filter(function (f) { return f.path.toLowerCase().indexOf(needle) !== -1; });
    if (hits.length === 0) {
      panel.appendChild(el("p", "note", "No files match."));
      return;
    }
    var rows = hits.slice(0, 200).map(function (f) {
      return { name: f.path, path: f.path, dir: false, size: f.size };
    });
    panel.appendChild(listing(rows));
  }

  function route() {
    var q = $("q").value.trim();
    if (q) return showSearch(q);
    var path = currentPath();
    if (fileMap.has(path)) return showFile(path);
    return showDir(path);
  }

  function init() {
    fetch("tree.json", { cache: "no-cache" }).then(function (r) { return r.json(); }).then(function (d) {
      data = d;
      data.files.forEach(function (f) { fileMap.set(f.path, f); });

      $("gh").href = data.repo;
      $("clone").textContent = "git clone " + data.repo + ".git";

      var s = $("summary");
      s.appendChild(el("span", null, data.commit.author));
      s.appendChild(el("span", null, data.commit.message));
      s.appendChild(el("span", "hash", data.commit.hash));
      s.appendChild(el("span", null, data.commit.date.slice(0, 10)));
      s.appendChild(el("span", null, data.files.length + " files"));

      $("foot").textContent = "Mirror of the GitHub repository at commit " + data.commit.hash +
        ". Files are shown with a .txt suffix because this host only serves certain file types.";

      $("copyclone").addEventListener("click", function () {
        var btn = $("copyclone");
        var text = $("clone").textContent;
        if (navigator.clipboard && navigator.clipboard.writeText) {
          navigator.clipboard.writeText(text).then(function () {
            btn.textContent = "Copied";
            setTimeout(function () { btn.textContent = "Copy"; }, 1500);
          });
        }
      });
      $("q").addEventListener("input", route);
      window.addEventListener("hashchange", function () { $("q").value = ""; route(); });
      route();
    }).catch(function (e) {
      $("panel").appendChild(el("p", "note", "Could not load tree.json (" + e.message + ")."));
    });
  }

  init();
})();
