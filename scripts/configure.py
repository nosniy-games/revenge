#!/usr/bin/env python3
"""Set only publishing metadata, and print concrete publish/install locations."""
from pathlib import Path
import argparse,json,re,subprocess
ROOT=Path(__file__).resolve().parents[1]
def main():
    p=argparse.ArgumentParser();p.add_argument('--owner');p.add_argument('--name');p.add_argument('--branch');args=p.parse_args()
    config=json.loads((ROOT/'repository.json').read_text())
    owner=args.owner
    if not owner and not config['owner']:
        result=subprocess.run(['git','remote','get-url','origin'],cwd=ROOT,capture_output=True,text=True)
        match=re.search(r'github\.com[:/]([^/]+)/([^/]+?)(?:\.git)?$',result.stdout.strip())
        if match: owner=match[1];config['name']=match[2]
    if owner:
        assert re.fullmatch(r'[A-Za-z0-9](?:[A-Za-z0-9-]{0,37}[A-Za-z0-9])?',owner),'Invalid GitHub owner'
        config['owner']=owner
    if args.name:
        assert re.fullmatch(r'[A-Za-z0-9_.-]+',args.name),'Invalid repository name'
        config['name']=args.name
    if args.branch:
        assert re.fullmatch(r'[A-Za-z0-9_./-]+',args.branch),'Invalid branch'
        config['branch']=args.branch
    assert config['owner'],'Set your repository owner with --owner YOUR_GITHUB_USERNAME'
    (ROOT/'repository.json').write_text(json.dumps(config,indent=2)+'\n')
    owner,name,branch=config['owner'],config['name'],config['branch']
    print(f'Repository: https://github.com/{owner}/{name}')
    print(f'git remote add origin https://github.com/{owner}/{name}.git')
    print('After pushing, a host supporting game:HttpGet and loadstring can load:')
    print(f'local Revenge = assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/{owner}/{name}/{branch}/dist/Revenge.luau")))()')
    print('These remote URLs become available only after the repository is published.')
if __name__=='__main__':main()
