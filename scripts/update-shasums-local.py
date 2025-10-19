#!/usr/bin/env python3
"""
Compute sha256sums for local package sources and update PKGBUILD's sha256sums array
for any local sources. This avoids calling makepkg -g in environments where it
has trouble with local paths.
"""
import os, re, hashlib
root = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
pkgs_dir = os.path.join(root, 'packages')

def compute_sha256(path):
    h = hashlib.sha256()
    with open(path, 'rb') as fh:
        for chunk in iter(lambda: fh.read(65536), b''):
            h.update(chunk)
    return h.hexdigest()

for name in sorted(os.listdir(pkgs_dir)):
    pkg = os.path.join(pkgs_dir, name)
    pkgb = os.path.join(pkg, 'PKGBUILD')
    if not os.path.isfile(pkgb):
        continue
    text = open(pkgb, 'r', encoding='utf-8').read()
    src_match = re.search(r'source\s*=\s*\((.*?)\)\s*', text, re.S)
    sha_match = re.search(r'sha256sums\s*=\s*\((.*?)\)\s*', text, re.S)
    if not src_match:
        print(f"{name}: no source=() array, skipping")
        continue
    sources = []
    toks = re.findall(r"'([^']*)'|\"([^\"]*)\"|([^\s]+)", src_match.group(1))
    for t in toks:
        token = next((x for x in t if x), '')
        if token:
            sources.append(token)
    old_shas = []
    if sha_match:
        toks2 = re.findall(r"'([^']*)'|\"([^\"]*)\"|([^\s]+)", sha_match.group(1))
        for t in toks2:
            token = next((x for x in t if x), '')
            if token:
                old_shas.append(token)
    # Ensure lists align
    while len(old_shas) < len(sources):
        old_shas.append('SKIP')
    new_shas = []
    changed = False
    for i, s in enumerate(sources):
        if s.startswith(('http://','https://','git+','file:')):
            # remote - leave existing value
            new_shas.append(old_shas[i] if i < len(old_shas) else 'SKIP')
            continue
        # local file: compute if exists in package dir
        local_path = os.path.join(pkg, s)
        if os.path.exists(local_path):
            sha = compute_sha256(local_path)
            new_shas.append(sha)
            if old_shas[i] != sha:
                changed = True
        else:
            new_shas.append(old_shas[i] if i < len(old_shas) else 'SKIP')
    if not sha_match:
        # Insert a new sha256sums array
        inset = "\n# SHA256 checksums (automatically generated)\nsha256sums=(%s)\n" % (' '.join(f"\'{h}\'" for h in new_shas))
        # place after source array
        new_text = re.sub(r'(source\s*=\s*\(.*?\)\s*)', r"\1" + inset, text, flags=re.S)
        open(pkgb, 'w', encoding='utf-8').write(new_text)
        print(f"{name}: inserted sha256sums for {len(new_shas)} sources")
    else:
        # replace existing sha256sums block
        new_block = "sha256sums=(%s)" % (' '.join(f"\'{h}\'" for h in new_shas))
        new_text = re.sub(r'sha256sums\s*=\s*\(.*?\)\s*', new_block + '\n', text, flags=re.S)
        if new_text != text:
            open(pkgb, 'w', encoding='utf-8').write(new_text)
            print(f"{name}: updated sha256sums ({sum(1 for a,b in zip(old_shas,new_shas) if a!=b)} changes)")
            changed = True
    if not changed:
        print(f"{name}: no changes needed")
