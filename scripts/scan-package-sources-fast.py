#!/usr/bin/env python3
"""
Faster scan: parse PKGBUILDs and look for local file existence and nearby candidates.
Skips known large directories to keep the scan quick.
"""
import os, re, json
root = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
pkgs_dir = os.path.join(root, 'packages')
exclude_prefixes = (
    os.path.join(root, 'linuix-from-scratch-resources'),
    os.path.join(root, 'build', 'vms'),
    os.path.join(root, 'build', 'output'),
    os.path.join(root, 'build', 'archiso-configs', ''),
    os.path.join(root, '.git'),
    os.path.join(root, 'out'),
)
report = {}
# helper to search for basename candidates in limited parts of the repo
def find_candidates(basename, limit=5):
    candidates = []
    for dirpath, dirnames, filenames in os.walk(root):
        # prune large or irrelevant directories
        skip = False
        for p in exclude_prefixes:
            if dirpath.startswith(p):
                skip = True
                break
        if skip:
            # don't descend into excluded dirs
            dirnames[:] = []
            continue
        if basename in filenames:
            candidates.append(os.path.relpath(os.path.join(dirpath, basename), root))
            if len(candidates) >= limit:
                break
    return candidates

for name in sorted(os.listdir(pkgs_dir)):
    pkg = os.path.join(pkgs_dir, name)
    pkgb = os.path.join(pkg, 'PKGBUILD')
    if not os.path.isfile(pkgb):
        continue
    text = open(pkgb, 'r', encoding='utf-8').read()
    src_match = re.search(r'source\s*=\s*\((.*?)\)\s*', text, re.S)
    sha_match = re.search(r'sha256sums\s*=\s*\((.*?)\)\s*', text, re.S)
    sources = []
    sha_tokens = []
    if src_match:
        inner = src_match.group(1)
        toks = re.findall(r"'([^']*)'|\"([^\"]*)\"|([^\s]+)", inner)
        for t in toks:
            token = next((x for x in t if x), '')
            if token:
                sources.append(token)
    if sha_match:
        inner = sha_match.group(1)
        toks = re.findall(r"'([^']*)'|\"([^\"]*)\"|([^\s]+)", inner)
        for t in toks:
            token = next((x for x in t if x), '')
            if token:
                sha_tokens.append(token)
    info = {'sources': [], 'sha256sums': sha_tokens}
    for s in sources:
        entry = {'name': s, 'status': None, 'candidates': []}
        if s.startswith(('http://','https://','git+','file:')):
            entry['status'] = 'remote'
        else:
            relpath = os.path.join(pkg, s)
            if os.path.exists(relpath):
                entry['status'] = 'local'
                entry['path'] = os.path.relpath(relpath, root)
            else:
                basename = os.path.basename(s)
                candidates = find_candidates(basename)
                if candidates:
                    entry['status'] = 'missing (candidates)'
                    entry['candidates'] = candidates
                else:
                    entry['status'] = 'missing'
        info['sources'].append(entry)
    report[name] = info
# print concise summary
print('Scan results (fast):')
for pkg, info in report.items():
    print(f"\nPackage: {pkg}")
    if not info['sources']:
        print('  (no source entries)')
        continue
    for entry in info['sources']:
        sname = entry['name']
        status = entry['status']
        if status == 'local':
            print(f"  OK (local): {sname} -> {entry['path']}")
        elif status == 'remote':
            print(f"  OK (remote): {sname}")
        elif status == 'missing (candidates)':
            print(f"  MISSING: {sname} (candidates found: {len(entry['candidates'])})")
            for c in entry['candidates']:
                print(f"    - {c}")
        else:
            print(f"  MISSING: {sname}")
# write compact JSON for later
outdir = os.path.join(root, 'out')
try:
    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, 'scan-report-fast.json'), 'w', encoding='utf-8') as fh:
        json.dump(report, fh, indent=2)
    print(f"\nDetailed JSON report written to out/scan-report-fast.json")
except Exception as e:
    print('Failed to write JSON report:', e)
