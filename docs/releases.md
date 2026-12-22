# Release and publishing

This source package is prepared for a new GitHub repository; no remote repository was created by the build.

1. Set the one required owner substitution:

```sh
python3 scripts/configure.py --owner YOUR_GITHUB_USERNAME
```

The repository name defaults to revenge. Optional `--name` and `--branch` override metadata in `repository.json`. Without --owner, the script can infer a GitHub owner/name from an existing origin remote. It prints concrete URLs and a host-specific remote-loading snippet. No remote URL is represented as live before publishing.

2. Validate and package:

```sh
python3 scripts/build.py
python3 scripts/check.py
python3 scripts/package.py
```

3. Create an empty GitHub repository under your account, initialize Git here if needed, and add the remote printed by configure.py. Commit source, docs, examples and generated dist, then push your configured branch. The archive intentionally excludes .git, tools, host profiles and intermediate outputs.

4. Run the native Studio checks, inspect/capture real screens and update `docs/validation.md` honestly. Add captured media through the instructions in previews.md. Runtime validation is a separate release gate, not implied by CI.

5. Create and push the tag `v0.1.0`. The release workflow validates the configured version/tag agreement, rebuilds/checks the package, and publishes a **draft** release with the standalone file, Studio model and source ZIP. Review the draft, attach real screenshots, and publish when your native validation is complete. The workflow has contents-write permission only in its release job.

The included CI runs on pushes and pull requests. No external runtime code is loaded by the library. GitHub-hosted runners need internet for pinned tool downloads and Python setup.

For a new version, update `repository.json`, the entry point Version, generated header in build.py, changelog and relevant docs, then rebuild. check.py verifies the runtime and metadata versions agree.
