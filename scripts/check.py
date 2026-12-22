#!/usr/bin/env python3
"""Compile all Luau, verify reproducible outputs, run real code against API doubles."""
from pathlib import Path
import subprocess, shutil, os, tempfile, sys, json, re, xml.etree.ElementTree as ET
ROOT=Path(__file__).resolve().parents[1]
def executable(name):
    local=ROOT/'.tools'/(name+('.exe' if os.name=='nt' else ''))
    path=os.environ.get(name.upper().replace('-','_')) or (str(local) if local.exists() else shutil.which(name))
    if not path: raise SystemExit(f'Missing {name}. Install Luau 0.751 and add it to PATH (docs/development.md).')
    return path
def main():
    compile=executable('luau-compile');runtime=executable('luau'); analyzer=executable('luau-analyze');formatter=executable('stylua')
    subprocess.run([sys.executable,str(ROOT/'scripts/build.py'),'--check'],check=True)
    subprocess.run([formatter,'--check','src','examples','tests'],cwd=ROOT,check=True)
    version=json.loads((ROOT/'repository.json').read_text())['version']
    assert re.search(r'Version\s*=\s*"'+re.escape(version)+r'"',(ROOT/'src/init.luau').read_text()), 'Runtime/metadata version mismatch'
    model=ET.fromstring((ROOT/'dist/Revenge.rbxmx').read_bytes())
    root=model.find("Item")
    assert root is not None and root.get('class')=='ModuleScript'
    assert root.find("Properties/string[@name='Name']").text=='Revenge'
    for item in root.findall("Item"):
        if item.get('class')=='ModuleScript':
            name=item.find("Properties/string[@name='Name']").text
            assert item.find("Properties/ProtectedString[@name='Source']").text==(ROOT/'src'/f'{name}.luau').read_text(), f'Model source mismatch: {name}'
    files=sorted(p for folder in ['src','examples','tests'] for p in (ROOT/folder).rglob('*.luau'))+[ROOT/'dist/Revenge.luau']
    for path in files: subprocess.run([compile,str(path)],check=True,stdout=subprocess.DEVNULL)
    subprocess.run([analyzer,str(ROOT/'src/Types.luau'),str(ROOT/'tests/Types.luau')],check=True)
    def expr(path):return '(function()\n'+(ROOT/path).read_text()+'\nend)()'
    harness='local Mock='+expr('tests/Mock.luau')+'\nMock.install(getfenv())\nlocal Revenge='+expr('dist/Revenge.luau')+'\n'
    harness+='local run='+expr('tests/Integration.luau')+'\nrun(Revenge,'+','.join(expr(p) for p in ['examples/Quickstart.luau','examples/Showcase.luau','tests/Studio.luau'])+',Mock)\n'
    with tempfile.TemporaryDirectory() as tmp:
        path=Path(tmp)/'integration.luau';path.write_text(harness)
        subprocess.run([runtime,str(path)],check=True)
    print(f'Compiled {len(files)} Luau files. Distribution and headless checks passed.')
if __name__=='__main__':main()
