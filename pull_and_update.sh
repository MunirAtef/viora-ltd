#!/bin/sh
# Pull the latest code and roll the app container forward.
#   ./pull_and_update.sh
# First time on a fresh VPS:
#   git clone https://github.com/MunirAtef/viora-ltd.git
#   podman compose up -d --build
#
# This checkout owns one container: its app. The database lives in the viora_charging_system
# deployment next door and is never started, stopped or rebuilt from here — the guards below
# refuse to run if that is not already true. Schema changes and the admin account are applied by
# the app's entrypoint on boot; catalogue seeding stays manual on purpose.
#
# Everything lives inside main(), called on the last line. That is not style: sh executes a
# script by byte offset as it reads it, and `git pull` below rewrites this very file. Without the
# wrapper the shell resumes at a stale offset in the new file and runs a spliced-together script
# — which is exactly how an earlier version came to delete the neighbouring project's container.
# The wrapper forces the whole file to be parsed before the first command runs; the re-exec after
# the pull is what makes the *new* logic take effect this run rather than the next one.
set -eu

main() {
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

	# podman-compose only learned the top-level `name:` key in 1.0.7, so on older ones the project
	# would fall back to the directory name. Exporting it is what keeps this deploy inside its own
	# project and out of the neighbouring one's containers.
	inherited=${COMPOSE_PROJECT_NAME:-}
	COMPOSE_PROJECT_NAME=$(sed -n 's/^name: *//p' compose.yaml | head -1)
	export COMPOSE_PROJECT_NAME
	if [ -n "$inherited" ] && [ "$inherited" != "$COMPOSE_PROJECT_NAME" ]; then
		echo "note: ignoring COMPOSE_PROJECT_NAME=$inherited from the environment,"
		echo "      this checkout is project $COMPOSE_PROJECT_NAME. Run 'unset COMPOSE_PROJECT_NAME'"
		echo "      before using podman compose by hand here, or it will target the other project."
	fi
	# an empty name would make the container names below match nothing — or worse, something else
	[ -n "$COMPOSE_PROJECT_NAME" ] || {
		echo "compose.yaml has no 'name:' — refusing to guess which project this is"
		exit 1
	}

	# The database is somebody else's container on somebody else's network. If that network is gone,
	# stop here: an app started without it cannot resolve `db` and would come up broken.
	network=$(sed -n 's/^DB_NETWORK=//p' .env | head -1)
	network=${network:-viora_charging_system_default}
	podman network exists "$network" || {
		echo "network $network does not exist — the database deployment is not running."
		echo "start it first, or set DB_NETWORK in .env to the right one:"
		echo "  podman network ls"
		exit 1
	}

	# 3000 belongs to the viora_charging_system app. Publishing here on it does not fail — it
	# just quietly takes over the port that deployment's nginx proxies to, which reads as this
	# app having "overwritten" the other site.
	case "$(sed -n 's/^APP_PORT=//p' .env | head -1)" in
	3000)
		echo "APP_PORT=3000 in .env, which is the viora_charging_system app's port."
		echo "pick another one (3010 is this project's default) and run again:"
		echo "  sed -i 's|^APP_PORT=.*|APP_PORT=3010|' .env"
		exit 1
		;;
	esac

	# compose substitutes these out of .env and dies with a Python traceback when one is absent
	missing=
	for key in ORIGIN POSTGRES_PASSWORD; do
		grep -qE "^${key}=." .env || missing="$missing $key"
	done
	[ -z "$missing" ] || {
		echo ".env is missing:$missing"
		echo "the database deployment's .env has them — copy those values rather than inventing new"
		echo "ones, the password there is the one the live database was initialised with."
		exit 1
	}

	before=$(git rev-parse HEAD)

	echo "› pulling from $(git remote get-url origin)"
	# --ff-only: a dirty or diverged checkout fails loudly here instead of half-deploying
	git pull --ff-only
	after=$(git rev-parse HEAD)

	if [ "$before" = "$after" ]; then
		echo "  already up to date — rebuilding anyway in case .env or images changed"
	else
		git --no-pager log --oneline "$before".."$after"
		# the pull may have rewritten this script and compose.yaml. Start again from the new
		# ones, carrying the new commit as a sentinel so this can never loop.
		if [ "${VIORA_REEXEC:-}" != "$after" ]; then
			echo "› deploy scripts changed, restarting with the new ones"
			VIORA_REEXEC=$after
			export VIORA_REEXEC
			exec "$0" "$@"
		fi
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

	# podman-compose reuses an existing container instead of recreating it, so a stale port
	# mapping survives every rebuild and the app quietly keeps answering on the old port
	published=$(podman port "${COMPOSE_PROJECT_NAME}_app_1" 3000/tcp 2>/dev/null | head -1)
	case "$published" in
	*:"$port")
		echo "  ${COMPOSE_PROJECT_NAME}_app_1 published on $published"
		;;
	*)
		echo "the container is published on '${published:-nothing}', not :$port"
		echo "something reused an older container. Check for a stale project name:"
		echo "  echo \$COMPOSE_PROJECT_NAME   # must be empty or $COMPOSE_PROJECT_NAME"
		echo "  podman ps -a --format '{{.Names}}  {{.Ports}}'"
		exit 1
		;;
	esac

	# images from previous builds pile up fast on a small VPS
	podman image prune -f >/dev/null

	# a wrong ORIGIN renders every page correctly and rejects every form POST as cross-site, so
	# it is worth reading back on each deploy rather than discovering it from a 403
	echo "✓ deployed $(git rev-parse --short HEAD) · serving $(podman exec "${COMPOSE_PROJECT_NAME}_app_1" printenv ORIGIN)"
}

main "$@"
