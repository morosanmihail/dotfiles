# Dotfiles management with GNU Stow.
#
# Which packages get stowed is decided by plain-text lists:
#   hosts/common      -> stowed on every machine
#   hosts/<hostname>  -> stowed only on that machine
# One package (top-level folder) per line, '#' starts a comment.
# Override the detected host with: DOTFILES_HOST=laptop just stow

set shell := ["bash", "-euo", "pipefail", "-c"]

dotfiles := justfile_directory()
target := home_directory()
host := env("DOTFILES_HOST", `hostnamectl hostname 2>/dev/null || cat /etc/hostname`)
pkgs := shell('for f in "$1/hosts/common" "$1/hosts/$2"; do if [ -f "$f" ]; then sed "s/#.*//" "$f"; fi; done | xargs', dotfiles, host)

stow := "stow --dir=" + quote(dotfiles) + " --target=" + quote(target)

# List recipes
default:
    @just --list --unsorted

# Show detected host and the packages it will stow
info:
    @echo "host:     {{ host }}"
    @echo "repo:     {{ dotfiles }}"
    @echo "target:   {{ target }}"
    @echo "packages: {{ pkgs }}"
    @[ -f "{{ dotfiles }}/hosts/{{ host }}" ] || echo "note:     no hosts/{{ host }} file, only common packages apply"

# Dry run: show what would be linked and report conflicts (default: this host's packages)
check *packages:
    {{ stow }} --no --verbose {{ if packages == "" { pkgs } else { packages } }}

# Create symlinks (default: this host's packages)
stow *packages:
    {{ stow }} --verbose {{ if packages == "" { pkgs } else { packages } }}

# Re-create symlinks, pruning stale ones left by deleted/renamed files
restow *packages:
    {{ stow }} --verbose --restow {{ if packages == "" { pkgs } else { packages } }}

# Remove symlinks for the given packages
unstow +packages:
    {{ stow }} --verbose --delete {{ packages }}

# Take over existing real files into a package, then show what changed (review before committing!)
adopt +packages:
    {{ stow }} --verbose --adopt {{ packages }}
    git -C "{{ dotfiles }}" status --short
    @echo "Adopted files overwrote the repo copies. Use 'git diff' to review, 'git restore <file>' to keep the repo version."

# Move an existing file or folder from $HOME into a package and link it back: just add btop ~/.config/btop
add package path:
    #!/usr/bin/env bash
    set -euo pipefail
    src="$(realpath --no-symlinks -- "{{ path }}")"
    case "$src" in "{{ target }}"/*) ;; *) echo "error: $src is not inside {{ target }}" >&2; exit 1 ;; esac
    if [ -L "$src" ]; then echo "error: $src is already a symlink" >&2; exit 1; fi
    if [ ! -e "$src" ]; then echo "error: $src does not exist" >&2; exit 1; fi
    rel="${src#"{{ target }}"/}"
    dest="{{ dotfiles }}/{{ package }}/$rel"
    if [ -e "$dest" ]; then echo "error: $dest already exists in the repo (use 'just adopt {{ package }}')" >&2; exit 1; fi
    mkdir -p "$(dirname "$dest")"
    mv -- "$src" "$dest"
    {{ stow }} --verbose "{{ package }}"
    if ! grep -qsxF "{{ package }}" "{{ dotfiles }}/hosts/common" "{{ dotfiles }}/hosts/{{ host }}"; then
        echo "note: add '{{ package }}' to hosts/common or hosts/{{ host }} so other machines stow it"
    fi

# Git status of the repo
status:
    git -C "{{ dotfiles }}" status --short --branch

# Pull remote changes, then restow so new/removed files are linked
pull: && restow
    git -C "{{ dotfiles }}" pull --rebase --autostash

# Commit everything and push
push message=("sync from " + host):
    git -C "{{ dotfiles }}" add --all
    git -C "{{ dotfiles }}" diff --cached --quiet || git -C "{{ dotfiles }}" commit --message "{{ message }}"
    git -C "{{ dotfiles }}" push

# Pull, restow, then commit and push local changes
sync message=("sync from " + host): pull (push message)

# List packages in the repo that are not in any hosts/ list
unlisted:
    #!/usr/bin/env bash
    cd "{{ dotfiles }}"
    for d in */; do
        d="${d%/}"
        [ "$d" = hosts ] && continue
        grep -qshxF "$d" hosts/* || echo "$d"
    done
