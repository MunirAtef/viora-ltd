# VIORA DIGITAL LIMITED

In-app coin top-up store. Pick the app → pick your country/currency → enter the player ID →
pick a package → pay → the admin confirms payment and credits the account.

```bash
cp .env.example .env    # DATABASE_URL + ADMIN_PASSWORD
npm install
npm run db:push         # applies schema.sql
npm run db:seed         # apps, countries, IMO packages, starting prices
npm run smoke           # money-path check (rolls back)
npm run dev
```

## Deploying (Podman, behind nginx)

nginx on the host owns the domain and the TLS certificate; this stack only serves plain HTTP.

**This checkout runs the app and nothing else.** The Postgres it talks to belongs to the
`viora_charging_system` deployment, is already running, and holds the live data — so `compose.yaml`
here declares no database and never restarts one. The app joins that project's network and reaches
Postgres by its `db` alias, the same way the neighbouring app does. Two deployments, one database,
separate ports.

```bash
git clone https://github.com/MunirAtef/viora-ltd.git && cd viora-ltd
cp .env.example .env      # fill in every blank, see below
podman compose up -d --build
```

Later deploys are one command — `./pull_and_update.sh` pulls, removes this project's app
container, rebuilds it and waits for it to answer. It refuses to run if the database network is
missing, refuses to finish if the container came up on the wrong port, and cannot touch the other
project's containers.

**Never export `COMPOSE_PROJECT_NAME=viora_charging_system` in a shell you then run compose from
here.** It overrides `name:` for the rest of that session, so every `podman compose` command
starts addressing the other deployment's containers and republishes this app on its port. If a
deploy lands somewhere unexpected, that variable is the first thing to check:

```bash
echo "$COMPOSE_PROJECT_NAME"   # must be empty, or viora-ltd
unset COMPOSE_PROJECT_NAME
```

`.env` must carry: `POSTGRES_USER` / `POSTGRES_PASSWORD` / `POSTGRES_DB` **copied from the
database deployment** (they are credentials for an existing database, not a new one), `ORIGIN`
(the public https URL nginx serves), `ADMIN_EMAIL` / `ADMIN_PASSWORD`, and the VAPID pair from
`npx web-push generate-vapid-keys`.

Optional knobs, all with working defaults:

| key | default | what it does |
|---|---|---|
| `APP_PORT` | `3010` | published port. nginx proxies here. Not 3000 — that is taken. |
| `APP_BIND` | `0.0.0.0` | set `127.0.0.1` to make nginx the only way in |
| `DB_NETWORK` | `viora_charging_system_default` | the existing network the database sits on |
| `DB_HOST` | `db` | its alias on that network |

Every boot the app applies `schema.sql` and ensures the admin account exists — both idempotent,
so restarts and redeploys are safe. Catalogue seeding stays manual so it can never re-enable a
package you disabled.

### The nginx side

`ORIGIN` must equal the public URL exactly — that single value is what the app treats as its
own address, and a form POST whose `Origin` differs is rejected as cross-site (403).

```nginx
location / {
    proxy_pass         http://127.0.0.1:3010;   # = APP_PORT in .env
    proxy_set_header   Host              $host;
    proxy_set_header   X-Forwarded-Proto $scheme;
    proxy_set_header   X-Forwarded-For   $proxy_add_x_forwarded_for;
}
```

Redirects come back relative (`Location: /account`), so they follow whatever domain nginx
serves. Session cookies are `Secure` and web push needs https — both are satisfied as long as
browsers reach nginx over TLS, which is already your setup's job.

**The database is published on a public port by the deployment that owns it**, not by this one.
Public Postgres is found by scanners within hours, so the password is the only thing between them
and the data: make it long, and never reuse it. Closing that port is a change to the other
project's compose file. What this one controls is its own front door — `APP_BIND=127.0.0.1` makes
nginx the only way in.

## Routes

- `/` apps (active / قريباً), country grid, packages, how it works, contact
- `/buy/[app]/[code]` order form → creates the order → `/orders/[ref]`
- `/orders/[ref]` receipt, payment instructions, status, self-service cancel before payment
- `/account` the customer's orders
- `/legal/[slug]` about · delivery · refund · terms · privacy · kyc
- `/admin` apps, countries, accounts · `/admin/countries/[code]` prices per app ·
  `/admin/orders` payment + fulfilment console

## Languages

English by default, Arabic on request. `src/lib/i18n/en.ts` is the source of truth for the
message shape and `ar.ts` is typed `typeof en`, so a missing or renamed key fails the build
instead of the page. Policy documents live the same way in `src/lib/legal/{en,ar}.ts`.

The choice is a `lang` cookie, resolved in `hooks.server.ts` into `locals.lang` and stamped onto
`<html lang dir>` before any CSS runs. The switcher in the header is a plain form POST to
`/lang`, so it works without JavaScript. Country names come from `Intl.DisplayNames` in whatever
language is showing, never from the `countries.name` column.

The invoice is always English — it is a legal document sent to banks and gateways.

## Notifications

Web push, standards-only — no Firebase, no vendor account. `npx web-push generate-vapid-keys`
once, put the pair in `.env` (`VAPID_PUBLIC_KEY`, `VAPID_PRIVATE_KEY`, `VAPID_SUBJECT`), and the
"تفعيل التنبيهات" button on `/account` and `/admin` subscribes that browser. Without the keys the
whole feature switches itself off and nothing else changes.

Admins get a push when an order is created; the customer gets one on every status change.
`notify()` in `src/lib/server/push.ts` swallows every failure — a push must never fail an order —
and deletes subscriptions the browser reports as gone (404/410).

Regenerating the VAPID keys invalidates existing subscriptions: everyone has to press the button
again. iOS only delivers web push to a site added to the Home Screen, which is why the app ships
a `manifest.webmanifest`.

## Model

A package (`quotas`) belongs to one app. Its price lives in `country_quotas`, in that
country's own currency, set by hand per country — there is no exchange-rate maths anywhere.

Order lifecycle (`src/lib/orders.ts`) is `awaiting_payment → paid → delivered`, with
`cancelled` and `refunded` as exits. Only the edges in `NEXT` are allowed, every transition
is guarded by the current status in SQL, and the DB rejects any status outside the list.
Wiring a gateway means driving the `awaiting_payment → paid` edge from its webhook instead
of the admin console.
