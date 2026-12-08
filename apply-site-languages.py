#!/usr/bin/env python3
"""Run from /etc/nixos:  python3 apply-site-languages.py
Adds a language legend (names + %), counts all languages like GitHub, and a Contributors box.
Aborts without changing anything if an anchor is missing; does nothing if already applied."""
import sys
def one(t, x, y, n=1):
    if t.count(x) != n:
        sys.exit("ANCHOR NOT FOUND (%d matches), nothing changed: %s" % (t.count(x), x[:70]))
    return t.replace(x, y)
B, J, C = "tools/build-site.sh", "site-src/app.js", "site-src/style.css"
b, j, c = (open(p).read() for p in (B, J, C))
if "contrib.tsv" in b:
    sys.exit("Already applied.")

# ---- build-site.sh
b = one(b, r'''COMMITS="$(git rev-list --count HEAD)"''', r'''# contributors: commit authors plus Co-authored-by trailers, counted per name (like GitHub)
{
  git log --format='%an'
  git log --format='%(trailers:key=Co-authored-by,valueonly)' | sed -E 's/[[:space:]]*<[^>]*>[[:space:]]*$//' | sed '/^[[:space:]]*$/d'
} | sort | uniq -c | sort -rn -k1,1 | sed -E 's/^[[:space:]]*([0-9]+)[[:space:]]+/\1\t/' > "$TMP/contrib.tsv"

COMMITS="$(git rev-list --count HEAD)"''')
b = one(b, r'''  printf ']};''', r'''  printf '],\ncontrib:[\n'
  esc < "$TMP/contrib.tsv" | awk -F'\t' '{printf "[\"%s\",%s],\n",$2,$1}'
  printf ']};''')

# ---- app.js
j = one(j, r'''if (/^(site-src|docs|tools)\//.test(f[0])) return;''', r'''if (/^docs\//.test(f[0])) return;''')
j = one(j, "  var LS = langStats();\n", "  var LS = langStats();\n  function pct(p) { return p > 0 && p < 0.1 ? \"<0.1%\" : p.toFixed(1) + \"%\"; }\n")
j = one(j, r'''" " + l.pct.toFixed(1) + '%"></i>'; }).join("");''', r'''" " + pct(l.pct) + '"></i>'; }).join("");''')
j = one(j, '''.join("");
    return '<div class="box stats">''', r'''.join("");
    var legend = LS.map(function (l) { return '<span class="lg"><i style="background:' + l.color + '"></i><b>' + esc(l.name) + "</b> " + pct(l.pct) + "</span>"; }).join("");
    var cs = R.contrib || [];
    var contribs = cs.length ? '<div class="contribs"><b>Contributors<span class="count">' + cs.length + "</span></b>" + cs.map(function (x) {
      var av = x[0] === R.author && R.avatar ? '<img class="av" src="' + esc(R.avatar) + '" alt="">' : '<span class="av">' + esc(x[0].charAt(0).toUpperCase()) + "</span>";
      return '<span class="ct">' + av + '<span class="cn">' + esc(x[0]) + '</span><span class="cc">' + x[1] + " commit" + (x[1] === 1 ? "" : "s") + "</span></span>";
    }).join("") + "</div>" : "";
    return '<div class="box stats">''')
j = one(j, r'''bar + "</div></div>";''', r'''bar + "</div>" + '<div class="langleg">' + legend + "</div>" + contribs + "</div>";''')
j = one(j, "Object.keys(authors).length", "nc", 2)
j = one(j, "authors[c[2]] = 1; });", "authors[c[2]] = 1; });\n    var nc = (R.contrib && R.contrib.length) || Object.keys(authors).length;")

# ---- style.css
c = one(c, ".langbar i{display:block;height:100%}\n", """.langbar i{display:block;height:100%;min-width:4px}
.langleg{display:flex;flex-wrap:wrap;gap:6px 18px;padding:8px 12px 10px;font-size:14.5px}
.langleg .lg{display:inline-flex;align-items:center;gap:7px;white-space:nowrap}
.langleg .lg i{display:inline-block;width:12px;height:12px;border:1px solid var(--ink)}
.contribs{display:flex;flex-wrap:wrap;align-items:center;gap:6px 18px;padding:8px 12px;border-top:1px dotted var(--ink);font-size:14.5px}
.contribs .count{background:var(--tag);border:1px solid var(--ink);padding:0 6px;font-size:13px;margin-left:6px;font-weight:400}
.contribs .ct{display:inline-flex;align-items:center;gap:8px}
.contribs .av{width:22px;height:22px;border-radius:50%;background:var(--pink);color:var(--bg);display:inline-flex;align-items:center;justify-content:center;font-size:12.5px;font-weight:700;flex:none;object-fit:cover}
.contribs .cc{color:var(--teal)}
""")
for p, t in ((B, b), (J, j), (C, c)):
    open(p, "w").write(t)
print("Applied. Now run: bash tools/build-site.sh")
