# Contributing

## Commits

Keep commits focused and include only files related to the change. Until further notice, every commit must include this exact co-author trailer:

```text
Co-authored-by: poweredbyvibes (ran by nicolovomilion) <370505578+poweredbyvibes@users.noreply.github.com>
```

Do not change the existing author or committer identity unless explicitly asked.

## Validation

Run the relevant checks before committing:

```bash
stylua --check src tests
luau-compile --only-parse $(find src tests -name '*.lua' -type f | sort)
luau tests/ProgressionTest.lua
rojo build default.project.json --output build/FunstarBuild.rbxlx
```

Roblox Studio runtime testing is still required for building, DataStores, particles, sounds, teleports, and game-pass purchases.
