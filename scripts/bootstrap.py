#!/usr/bin/env python3
"""Install pinned development tools locally. Runtime consumers need none of these."""
from pathlib import Path
import hashlib, io, platform, urllib.request, zipfile
ROOT=Path(__file__).resolve().parents[1]
LUAU='0.751'; STYLUA='v2.3.1'
CHECKSUMS={
 'luau-ubuntu.zip':'5078ded062b0fbc9a9250974b4bcaa6cd10886c24ca4cefa75ef6ab6bd4af1e9',
 'luau-macos.zip':'446153455a46a700fd7edecb3b73df98e773735d4fb8fee7bc50c6af308d7091',
 'luau-windows.zip':'07381c4c45006cbf4e26082729163ad89a7dea41430430c5dbb1322ab99e1752',
 'stylua-linux-x86_64.zip':'f0cfea40b3d72223497fa1650061f866e0d19a93a871aae22d3849f1bc9c2722',
 'stylua-macos-x86_64.zip':'16f661951bfc984ea6e0157f9495c8192b91f9c2f3b27e6b46db95c315281e92',
 'stylua-macos-aarch64.zip':'e212e6c21e76c2b1d0f10f8dcf50ec3b5f03f02da7597e0679f539eb18ba0d53',
 'stylua-windows-x86_64.zip':'70fc56d7361c20e858bd9c3b3b643e44dc2e2007b670c816ba7fb032956e3baa',
}
def main():
    system=platform.system();arch=platform.machine().lower()
    assert system in ('Linux','Darwin','Windows'),f'Unsupported development host: {system}'
    if system!='Darwin':assert arch in ('x86_64','amd64'), 'Use an x86-64 host for the pinned Luau binary.'
    luau={'Linux':'ubuntu','Darwin':'macos','Windows':'windows'}[system]
    sty={'Linux':'linux','Darwin':'macos','Windows':'windows'}[system]
    cpu='aarch64' if arch in ('arm64','aarch64') else 'x86_64'
    packages=[('luau-lang/luau',LUAU,f'luau-{luau}.zip'),('JohnnyMorganz/StyLua',STYLUA,f'stylua-{sty}-{cpu}.zip')]
    directory=ROOT/'.tools';directory.mkdir(exist_ok=True)
    for repo,tag,filename in packages:
        url=f'https://github.com/{repo}/releases/download/{tag}/{filename}'
        data=urllib.request.urlopen(url,timeout=60).read()
        assert hashlib.sha256(data).hexdigest()==CHECKSUMS[filename],f'Checksum mismatch: {filename}'
        with zipfile.ZipFile(io.BytesIO(data)) as archive:
            for info in archive.infolist():
                if info.is_dir():continue
                # Only install leaf files; do not trust an archive's paths.
                path=directory/Path(info.filename).name;path.write_bytes(archive.read(info));path.chmod(0o755)
        print(f'Installed {repo} {tag}')
if __name__=='__main__':main()
