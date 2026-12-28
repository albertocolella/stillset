"""Builds the site's privacy and safety notice pages from docs/privacy*.md and
docs/notices*.md.

Usage: python3 site/build.py
The app keeps those texts in step with its own; run this after they change and
commit the result. Publishing the site runs it too.
"""
import html, pathlib, re

out = pathlib.Path(__file__).resolve().parent
app = out.parent

# the same ring as in home.py
RING = '<svg width="28" height="28" viewBox="0 0 512 512" aria-hidden="true"><defs><linearGradient id="logo" gradientUnits="userSpaceOnUse" x1="96" y1="96" x2="416" y2="416"><stop stop-color="#B5FFE0"></stop><stop offset=".5" stop-color="#45DEC6"></stop><stop offset="1" stop-color="#1F8FD0"></stop></linearGradient></defs><path d="M321 77.5 A190 190 0 1 1 134 110" fill="none" stroke="url(#logo)" stroke-width="62" stroke-linecap="round"></path></svg>'
CSS = """
@font-face{font-family:"Space Grotesk";src:url(../fonts/space-grotesk.woff2) format("woff2");font-weight:300 700;font-display:swap}
:root{color-scheme:dark}
body{margin:0;background:#02070C;color:#EDEDED;font:16px/1.6 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
main{max-width:680px;margin:0 auto;padding:40px 22px 64px}
h1{font-size:30px;line-height:1.2;margin:0 0 6px}
h2{font-size:19px;margin:32px 0 6px}
p{margin:8px 0;color:#C9D3DB}
em{color:#A2B1BD;font-style:normal}
a{color:#58CBFF}
.brand{display:inline-flex;align-items:center;gap:10px;min-height:44px;margin-bottom:20px;font:600 23px/1 "Space Grotesk",system-ui,sans-serif;letter-spacing:-.03em;color:#F4F4F5;text-decoration:none}
.brand b{font-weight:inherit;color:#58CBFF}
"""

def inline(t):
    t = html.escape(t, quote=False)
    t = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", lambda m: f'<a href="{m[2]}">{m[1]}</a>', t)
    return re.sub(r"_([^_]+)_", r"<em>\1</em>", t)

def page(md, lang, home, links):
    title = None
    body = []
    for block in re.split(r"\n\s*\n", re.sub(r"<!--.*?-->", "", md, flags=re.S).strip()):
        block = " ".join(block.split("\n")).strip()
        if block.startswith("# "):
            title = block[2:]
            body.append(f"<h1>{inline(title)}</h1>")
        elif block.startswith("## "):
            body.append(f"<h2>{inline(block[3:])}</h2>")
        else:
            for src, dst in links.items():
                block = block.replace(f"]({src})", f"]({dst})")
            body.append(f"<p>{inline(block)}</p>")
    return f"""<!DOCTYPE html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)}</title>
<meta name="theme-color" content="#02070C">
<link rel="icon" href="../img/icona.svg" type="image/svg+xml">
<style>{CSS}</style>
</head>
<body><main>
<a class="brand" href="{home}">{RING}<span>Still<b>set</b></span></a>
{chr(10).join(body)}
</main></body>
</html>
"""

OTHERS = ["it", "es", "pt", "de", "fr"]
LINKS = {
    f"{name}{end}.md": f"../{name}{end}/" for name in ("privacy", "notices") for end in ("", *(f"-{code}" for code in OTHERS))
}

pages = {
    **{f"{name}/index.html": (f"{name}.md", "en", "../", LINKS) for name in ("privacy", "notices")},
    **{
        f"{name}-{code}/index.html": (f"{name}-{code}.md", "pt-BR" if code == "pt" else code, f"../{code}/", LINKS)
        for name in ("privacy", "notices")
        for code in OTHERS
    },
}
for path, (src, lang, home, links) in pages.items():
    target = out / path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(page((app / "docs" / src).read_text(), lang, home, links))
    print("wrote", path)
