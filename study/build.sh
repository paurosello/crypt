#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
dest=$PWD/.build/$1
if [ -x .build/clang ]; then export BLOOD_CC=$PWD/.build/clang; fi
mkdir -p "$dest/libs"
case "$1" in
  original|cache) git archive 1170e67be7b5f88ca4e2fbfdf47d375fe5a90025 libs/post libs/letter libs/sqlite | tar -x -C "$dest" ;;
  migrated) cp -R libs/post libs/letter libs/sqlite "$dest/libs/" ;;
  *) exit 2 ;;
esac
if [ "$1" = cache ]; then
  sed -i '71,110{s/let st = db.prepare(\(.*\))?$/let query = \1\n    let st = db.prepare_cached(query)?/;s/defer { let _ = try st.close() }/defer { db.release_cached(query, move st) }/;}' "$dest/libs/post/labels.blood"
fi
echo 'Workspace { members: ["libs/sqlite", "libs/letter", "libs/post"], default: ["libs/post"] }' > "$dest/workspace.blood"
cp study/*.blood "$dest/libs/post/"
sed -i 's/caps: \[.Clock, .Fs\]/caps: [.Clock, .Fs, .Env, .Stdio]/' "$dest/libs/post/package.blood"
sed -i '/name: "post"/a\    entry: "post.main"' "$dest/libs/post/package.blood"
cd "$dest"
blood build post.main --release -o run
