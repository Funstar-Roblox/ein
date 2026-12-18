# Contributing

## Commits

Keep commits focused and include only files related to the change. Until further notice, every commit must include this exact co-author trailer:

```text
Co-authored-by: poweredbyvibes <370505578+poweredbyvibes@users.noreply.github.com>
```

Do not change the existing author or committer identity unless explicitly asked.

## Validation

Run the relevant checks before committing:

```bash
stylua --check src tests
luau-compile --only-parse $(find src tests -name '*.lua' -type f | sort)
luau tests/ProgressionTest.lua
luau tests/PartyTest.lua
python3 tools/validate_assets.py
rojo build default.project.json --output build/BuildACarnival.rbxlx
```

GitHub Actions runs these checks on pull requests and pushes to `main`. If you change the promotional artwork, also regenerate and validate it:

```bash
python3 -m pip install -r tools/requirements-assets.txt
python3 tools/generate_assets.py
python3 tools/validate_assets.py
```

Roblox Studio runtime testing is still required for building, DataStores, friendship checks, Pip's animation, the big-top and carnival arch, particles, sounds, teleports, and game-pass purchases.
