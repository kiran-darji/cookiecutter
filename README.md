# cookiecutter

Personal project generator built on [copier](https://copier.readthedocs.io/).
Each generated project gets a local git repo, an initial commit, and (optionally)
a matching GitHub repo created and pushed via `gh`.

## Requirements

- [uv](https://docs.astral.sh/uv/) (copier >= 9.5 runs via `uvx`)
- [just](https://github.com/casey/just)
- [gh](https://cli.github.com/), authenticated (`gh auth login`)

## Usage

```sh
just new my-project              # python project in ../my-project + private GitHub repo
just new my-project python ~/src # choose language and destination dir
just new-local my-project        # same, but skip GitHub
just update ../my-project        # pull template changes into an existing project
just templates                   # list available language templates
just test                        # generate a throwaway project and run its lint + tests
just test rust -d crate_kind=leptos  # extra args go to copier
```

Copier asks the remaining questions interactively (description, visibility,
whether to add PyTorch, etc.). Answers are stored in `.copier-answers.yml`
in the generated project so `just update` can re-apply template changes.

## Templates

| Language | Contents |
|----------|----------|
| python   | uv + `uv_build`, ruff, pytest, justfile, `src/` layout, optional torch/torchvision |
| rust     | cargo (bin+lib, lib, or Leptos CSR site built with trunk), rust-toolchain.toml, clippy, rustfmt, justfile, `tests/` integration tests |

## Adding a language

```sh
just new-template rust
```

This creates `templates/rust/` and registers `rust` in the `language` choices in
`copier.yml`. Then add language-specific questions and `_tasks` to `copier.yml`,
gated with `when: "{{ language == 'rust' }}"`.

## Layout

```
copier.yml            # single copier config; _subdirectory = templates/<language>
justfile              # entry points
templates/<language>/ # template files (*.jinja are rendered)
```
