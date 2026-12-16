# kyclark.github.io

Source for https://kyclark.github.io, built with [Zola](https://www.getzola.org).

- `content/`: one Markdown file per page
- `data/`: books, software, featured items and resume, as TOML
- `templates/`, `static/`: HTML templates, CSS, images
- `frogs/`: the Frogs game, written in Elm

## Editing

Preview locally with `zola serve`, then commit and push to `main`. The
Pages workflow (`.github/workflows/pages.yml`) builds the site and deploys
it, usually within a minute or two. Its Zola version is set in that
workflow; keep it in step with your local `zola --version`.

## Frogs

The game's compiled `static/frogs.js` is committed, so building the site
needs only Zola. After changing `frogs/src/Frogs.elm`, run
`frogs/build.sh` (Elm 0.19.1) and commit `static/frogs.js`.
