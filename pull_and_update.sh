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

# The live containers, network and volume all hang off the compose project name, not off this
# directory's name. podman-compose only learned the top-level `name:` key in 1.0.7, so exporting
# it is what actually holds on older ones — without it the project would fall back to the
# directory name and compose would build a second, empty database beside the real one.
COMPOSE_PROJECT_NAME=$(sed -n 's/^name: *//p' compose.yaml | head -1)
export COMPOSE_PROJECT_NAME

podman volume exists "${COMPOSE_PROJECT_NAME}_pgdata" || {
	echo "no ${COMPOSE_PROJECT_NAME}_pgdata volume — compose would create an empty database."
	echo "check 'name:' in compose.yaml against 'podman volume ls', or run the first deploy with:"
	echo "  podman compose up -d --build"
	exit 1
}

# compose substitutes these out of .env and dies with a Python traceback when one is absent
missing=
for key in ORIGIN POSTGRES_PASSWORD; do
	grep -qE "^${key}=." .env || missing="$missing $key"
done
[ -z "$missing" ] || {
	echo ".env is missing:$missing"
	echo "the previous checkout's .env has them — copy that file over rather than rebuilding it,"
	echo "the database password in it is the one the live volume was initialised with."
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

# podman-compose 1.0.x never recreates a container: on a name clash it prints an error and falls
# back to `podman start`, so the old container keeps the port mapping and environment it was
# created with and a rebuilt image is simply ignored. Removing it here is what makes `up` build a
# new one. (`up --force-recreate` is not the answer — on 1.0.x it takes the whole project down,
# database included.) Both name spellings appear because podman-compose joins with _ and docker
# compose with -; errors are deliberately not silenced, a failed removal must stop the deploy.
echo "› removing the old app container"
for name in "${COMPOSE_PROJECT_NAME}_app_1" "${COMPOSE_PROJECT_NAME}-app-1"; do
	if podman container exists "$name"; then
		podman rm -f "$name"
	fi
done

# A no-op when the database is already up, and a plain start off the existing volume when it is
# not — this does not depend on how a given compose version resolves depends_on for one service.
podman compose up -d db

echo "› rebuilding and starting the app"
podman compose up -d --build app

# read the published port out of .env rather than sourcing it — one line, no surprises from
# quoting in the secret values
port=$(sed -n 's/^APP_PORT=\([0-9]*\).*/\1/p' .env)
port=${port:-3010}

echo "› waiting for the app on :$port"
i=0
until curl -fsS -o /dev/null "http://127.0.0.1:$port/"; do
	i=$((i + 1))
	[ "$i" -lt 30 ] || {
		echo "app did not answer on :$port after 60s"
		echo "  podman compose logs app"
		echo "  podman port ${COMPOSE_PROJECT_NAME}_app_1   # published port must match APP_PORT"
		exit 1
	}
	sleep 2
done

# images from previous builds pile up fast on a small VPS
podman image prune -f >/dev/null

echo "✓ deployed $(git rev-parse --short HEAD)"
