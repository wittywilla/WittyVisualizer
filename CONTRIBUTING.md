# Contributing to WittyVisualizer

WittyVisualizer is part of [WittyMediaServer](https://github.com/wittywilla/WittyMediaServer). How to set up, build and test the whole project is in its [CONTRIBUTING.md](https://github.com/wittywilla/WittyMediaServer/blob/HEAD/CONTRIBUTING.md); this page covers what is particular to this repository.

- **Broken?** Open an [issue](https://github.com/wittywilla/WittyVisualizer/issues/new/choose). **An idea or a question?** Use [Discussions](https://github.com/wittywilla/WittyMediaServer/discussions). **A security problem?** See [SECURITY.md](SECURITY.md).
- **Branches:** work goes on `testing`. Commit titles say what changed.
- **Checks:** CI must pass before a PR can merge. Run the repository's tests locally first.
- **Before a package:** `cargo test -p wittyvisualizer-build --test render -- --ignored` plays minutes of made-up music to every effect and counts its flashes. It takes some minutes on a graphics card, and has to pass. The usual tests do the same for a few seconds.
- **The web part:** `npm run build` and `npm test` in `web/`. Some of its tests draw in Chrome, without a window or sound. They are left out where there is none; `WITTY_REQUIRE_BROWSER=1` makes that a failure, and `WITTY_CHROME` names the program.
- **No media titles or brand names** in code, docs, commits or screenshots; use made-up titles in examples and tests.
- **Licence:** by contributing you agree your change is released under the repository's [LICENSE](LICENSE).
