#!/usr/bin/env python3
"""Create a clean source release archive with generated distributions included."""
from pathlib import Path
import argparse,json,zipfile
ROOT=Path(__file__).resolve().parents[1]
def main():
    parser=argparse.ArgumentParser();parser.add_argument('--output');args=parser.parse_args()
    version=json.loads((ROOT/'repository.json').read_text())['version']
    output=Path(args.output).resolve() if args.output else ROOT/'dist'/f'revenge-v{version}.zip'
    excluded={'.git','.tools','__pycache__','RevengeProfiles'}
    files=sorted(p for p in ROOT.rglob('*') if p.is_file() and not any(x in excluded for x in p.relative_to(ROOT).parts) and p.suffix not in ('.zip','.pyc') and p.resolve()!=output)
    output.parent.mkdir(parents=True,exist_ok=True)
    with zipfile.ZipFile(output,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as archive:
        for path in files:
            info=zipfile.ZipInfo('revenge/'+path.relative_to(ROOT).as_posix(),date_time=(2026,12,22,12,0,0))
            info.compress_type=zipfile.ZIP_DEFLATED;info.external_attr=0o100644<<16
            archive.writestr(info,path.read_bytes())
    with zipfile.ZipFile(output) as archive:
        assert archive.testzip() is None
        for name in ['README.md','LICENSE','dist/Revenge.luau','dist/Revenge.rbxmx','examples/Showcase.luau']:
            assert 'revenge/'+name in archive.namelist(),name
    print(f'{output}: {len(files)} files, {output.stat().st_size:,} bytes, ZIP verified')
if __name__=='__main__':main()
