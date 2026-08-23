#!/bin/sh
# Pull the latest code and roll the app container forward.
#   ./pull_and_update.sh
# First time on a fresh VPS:
#   git clone https://github.com/MunirAtef/viora-ltd.git
#   podman compose up -d --build
#
# Only the app is recreated — the database container and its volume are left alone, so this is
# safe to run on a live deployment. Schema changes and the admin account are applied by the
# app's entrypoint on boot; catalogue seeding stays manual on purpose.
set -eu

cd "$(dirname "$0")"

[ -d .git ] || {
	echo "not a git checkout — clone it first:"
	echo "  git clone https://github.com/MunirAtef/viora-ltd.git"
	exit 1
}
[ -f .env ] || {
	echo ".env is missing — copy .env.example and fill it in before deploying"
	exit 1
}

# The live database hangs off the project name pinned in compose.yaml, not off this directory's
# name. If that volume is missing, compose is about to build a second, empty database instead of
# using the real one — stop before that happens.
project=$(sed -n 's/^name: *//p' compose.yaml | head -1)
podman volume exists "${project}_pgdata" || {
	echo "no ${project}_pgdata volume — compose would create an empty database."
	echo "check 'name:' in compose.yaml against 'podman volume ls', or run the first deploy with:"
	echo "  podman compose up -d --build"
	exit 1
}

before=$(git rev-parse HEAD)

echo "› pulling from $(git remote get-url origin)"
# --ff-only: a dirty or diverged checkout fails loudly here instead of half-deploying
git pull --ff-only

if [ "$before" = "$(git rev-parse HEAD)" ]; then
	echo "  already up to date — rebuilding anyway in case .env or images changed"
else
	git --no-pager log --oneline "$before"..HEAD
fi

# --force-recreate removes the running app container and starts a fresh one even when the image
# digest did not move, so an .env change alone is enough to take effect. `db` is not listed, so
# it keeps running and keeps its data.
echo "› rebuilding and recreating the app container"
podman compose up -d --build --force-recreate app

# read the published port out of .env rather than sourcing it — one line, no surprises from
# quoting in the secret values
port=$(sed -n 's/^APP_PORT=\([0-9]*\).*/\1/p' .env)
port=${port:-3000}

echo "› waiting for the app on :$port"
i=0
until curl -fsS -o /dev/null "http://127.0.0.1:$port/"; do
	i=$((i + 1))
	[ "$i" -lt 30 ] || {
		echo "app did not come up — podman compose logs app"
		exit 1
	}
	sleep 2
done

# images from previous builds pile up fast on a small VPS
podman image prune -f >/dev/null

echo "✓ deployed $(git rev-parse --short HEAD)"
