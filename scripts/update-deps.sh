#!/usr/bin/env bash
# Moves the @jbrowse packages together to the newer of their `latest` and
# `next` releases, every other dependency to the newest its registry release
# allows, then rebuilds the htmlwidget bundles. Give a version to take that
# @jbrowse release instead. pnpm-workspace.yaml's minimumReleaseAge, if set,
# is not applied to the @jbrowse packages. Prints what changed, one
# `name old -> new` per line. The update-deps workflow runs it.
set -euo pipefail
cd "$(dirname "$0")/.."

jbrowse=(@jbrowse/react-app2 @jbrowse/react-linear-genome-view2 @jbrowse/capture)

# Prereleases go out under `next`, so `latest` alone can name one older than
# the bundle: take whichever of the two was published last.
newest=${1:-$(curl -fsSL https://registry.npmjs.org/@jbrowse%2freact-app2 | jq -r '
  .["dist-tags"] as $tags | .time as $time
  | [$tags.latest, $tags.next] | map(select(. != null))
  | max_by($time[.])')}

# the trees are too large for an argument list
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
pnpm list --depth Infinity --json > "$tmp/before.json"
pnpm add --save-exact --silent "${jbrowse[@]/%/@$newest}" >&2
# the @jbrowse packages are pinned; the rest move to their latest releases
pnpm update --latest --silent '!@jbrowse/*' >&2
pnpm install --frozen-lockfile --silent >&2
pnpm build >&2
pnpm list --depth Infinity --json > "$tmp/after.json"

node --input-type=module -e '
  import { readFileSync } from "node:fs"
  const walk = (tree, out = new Map()) => {
    for (const [name, dep] of Object.entries(tree ?? {})) {
      out.set(name, dep.version)
      walk(dep.dependencies, out)
    }
    return out
  }
  const [before, after] = process.argv.slice(1).map(file => {
    const [project] = JSON.parse(readFileSync(file, "utf8"))
    return walk({ ...project.dependencies, ...project.devDependencies })
  })
  for (const [name, version] of after) {
    if (before.get(name) !== version) {
      console.log(`${name} ${before.get(name) ?? "(new)"} -> ${version}`)
    }
  }
' "$tmp/before.json" "$tmp/after.json"
