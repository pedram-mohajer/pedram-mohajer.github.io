#!/bin/bash
set -e

REPO="$HOME/Desktop/pedram-mohajer.github.io"
WORKTREE="/tmp/pedram-gh-pages"
DEST_REL="assets/img/prof_pic_2026.jpg"
DEST="$REPO/$DEST_REL"

cd "$REPO"

# Accept either profile.png or profile.jpg
if [ -f "$REPO/profile.png" ]; then
    SOURCE="$REPO/profile.png"
    echo "Using profile.png"
    sips -s format jpeg "$SOURCE" --out "$DEST" >/dev/null
elif [ -f "$REPO/profile.jpg" ]; then
    SOURCE="$REPO/profile.jpg"
    echo "Using profile.jpg"
    cp "$SOURCE" "$DEST"
else
    echo "ERROR: profile.png or profile.jpg not found."
    exit 1
fi

# Make sure website points to correct image
sed -i '' -E 's/image: .*/image: prof_pic_2026.jpg/' _pages/about.md

# Push main
git add "$DEST_REL" _pages/about.md

if ! git diff --cached --quiet; then
    git commit -m "Update profile photo"
    git push origin main
fi

# Push deployed gh-pages directly
git fetch origin
rm -rf "$WORKTREE"
git worktree add -B gh-pages "$WORKTREE" origin/gh-pages

cp "$DEST" "$WORKTREE/$DEST_REL"

cd "$WORKTREE"
git add "$DEST_REL"

if ! git diff --cached --quiet; then
    git commit -m "Update deployed profile photo"
    git push origin gh-pages
fi

cd "$REPO"
git worktree remove "$WORKTREE"

git fetch origin

echo ""
echo "Local image:"
md5 "$DEST"

echo "Deployed image:"
git show "origin/gh-pages:$DEST_REL" | md5

echo ""
echo "DONE"