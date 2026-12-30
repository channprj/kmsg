#!/bin/sh
# Issues the next version, writes it to VERSION, commits VERSION and .headver2,
# and tags v<version>. With the argument "major", raises head by one first.
set -eu

die() {
  echo "release: $*" >&2
  exit 1
}

# Separate assignment: set -e then stops outside a git repository.
root=$(git rev-parse --show-toplevel)
cd "$root"

# next and bump must see the same moment, or the week could change between them.
export HEADVER2_NOW="${HEADVER2_NOW:-$(date +%s)}"
version=$(sh scripts/headver2.sh next)
head=${version%%.*}
if [ "${1:-}" = major ]; then
  head=$((head + 1))
  version=$head.${version#*.}
fi

# Refuse before anything changes.
! git rev-parse -q --verify "refs/tags/v$version" >/dev/null || die "tag v$version already exists"
[ ! -e .headver2.lock ] || die ".headver2.lock exists; another bump is running, or one left it behind"

if [ "${1:-}" = major ]; then
  sed "s/^head=.*/head=$head/" .headver2 > .headver2.tmp
  mv .headver2.tmp .headver2
fi
version=$(sh scripts/headver2.sh bump)
printf '%s\n' "$version" > VERSION

git add -- VERSION .headver2
git commit -q -m "chore(release): v$version" -- VERSION .headver2
git tag -a "v$version" -m "v$version"
echo "$version  (committed, tagged v$version)"
