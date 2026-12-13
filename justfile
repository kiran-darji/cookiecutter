# Project generator built on copier.
# Usage: just new <name> [language] [dest-dir]

copier := "uvx 'copier>=9.5'"
templates_dir := justfile_directory() / "templates"

# List available commands
default:
    @just --list

# Create a new project (and GitHub repo) from a template
new name language="python" dest=(justfile_directory() / ".."):
    {{copier}} copy --trust --vcs-ref=HEAD \
        -d language={{language}} -d project_name={{name}} \
        "{{justfile_directory()}}" "{{dest}}/{{name}}"

# Create a new project locally only (no GitHub repo)
new-local name language="python" dest=(justfile_directory() / ".."):
    {{copier}} copy --trust --vcs-ref=HEAD \
        -d language={{language}} -d project_name={{name}} -d create_github_repo=false \
        "{{justfile_directory()}}" "{{dest}}/{{name}}"

# Update an existing generated project to the latest template
update path=".":
    cd "{{path}}" && {{copier}} update --trust

# List available language templates
templates:
    @ls -1 "{{templates_dir}}"

# Scaffold a new language template and register it in copier.yml
new-template language:
    #!/usr/bin/env bash
    set -euo pipefail
    dir="{{templates_dir}}/{{language}}"
    if [ -e "$dir" ]; then echo "Template '{{language}}' already exists" >&2; exit 1; fi
    mkdir -p "$dir"
    cp "{{templates_dir}}/python/{{{{ _copier_conf.answers_file }}.jinja" "$dir/"
    printf '# {{{{ project_name }}\n\n{{{{ description }}\n' > "$dir/README.md.jinja"
    printf '# List available commands\ndefault:\n    @just --list\n' > "$dir/justfile"
    sed -i 's/^    # <<< languages$/    - {{language}}\n    # <<< languages/' "{{justfile_directory()}}/copier.yml"
    echo "Created $dir and added '{{language}}' to copier.yml choices."
    echo "Next: add language-specific questions/tasks to copier.yml, gated with: when: {{{{ language == '{{language}}' }}"

# Smoke-test a template by generating it into a temp dir (no GitHub)
test language="python" *args:
    #!/usr/bin/env bash
    set -euo pipefail
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    {{copier}} copy --trust --vcs-ref=HEAD --defaults \
        -d language={{language}} -d project_name=smoke-test -d create_github_repo=false {{args}} \
        "{{justfile_directory()}}" "$tmp/smoke-test"
    cd "$tmp/smoke-test" && just lint && just test
