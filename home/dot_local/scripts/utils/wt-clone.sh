#!/usr/bin/env bash
set -euo pipefail

# wt-clone <repo>
#
# <repo> can be any of:
#   https://github.com/owner/repo.git   full URL (any host)
#   git@github.com:owner/repo.git       SSH URL
#   owner/repo.git  or  owner/repo      short form, looked up on GitHub
#
# Clones a repo into ~/repos/<name>/ using the "bare repo + worktrees" layout:
#
#   ~/repos/<name>/.git/    all of git's data (history, branches, ...)
#   ~/repos/<name>/main/    the main branch, checked out and ready to work in
#
# Other branches go next to main/ with:
#   wt switch feat      existing remote branch -> ~/repos/<repo-name>/feat/
#   wt switch -c feat   brand-new branch based on the default branch -> ~/repos/<name>/feat/

if [[ $# -ne 1 ]]; then
    echo "usage: wt-clone <repo>" >&2
    exit 1
fi

url=$1

# Short form (owner/repo) has no "://" and no "git@" -> turn it into a GitHub URL
if [[ ! $url =~ ://|^git@ ]]; then
    url=https://github.com/$url
fi

# Work out the repo name from the URL: .../caelestia.git -> caelestia
name=$(basename -- "$url")
name=${name%.git}
root=~/repos/$name

# Stop if this repo is already cloned
if [[ -e $root ]]; then
    echo "clone: $root already exists" >&2
    exit 1
fi

# Download git's data into .git, with no files checked out (--bare).
# --filter=blob:none = skip old versions of files; git fetches them later only if needed
# --single-branch    = create a local branch only for main (others come from wt switch)
git clone --bare --single-branch --filter=blob:none "$url" "$root/.git"

# Make `git fetch` download ALL branches from GitHub as origin/<branch>,
# so `wt switch <branch>` can find them
git -C "$root" config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git -C "$root" fetch origin

# Find the default branch name (usually "main", sometimes "master")
main=$(git -C "$root" symbolic-ref --short HEAD)

# Check out the default branch into its own folder: ~/repos/<name>/main/
git -C "$root" worktree add "$root/$main" "$main"

# Link local main to origin/main, so plain `git pull` and `git push` just work
git -C "$root/$main" branch -u "origin/$main"

echo "cloned to $root/$main"
