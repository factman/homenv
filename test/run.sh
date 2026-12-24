#!/usr/bin/env bash
# homenv's own tests.
#
#   test/run.sh            fast tests: no containers are started (about a minute)
#   test/run.sh --docker   also builds and runs a real project (needs a running Docker; a few minutes)
#   test/run.sh NAME...    only the test groups named (see the list at the bottom)
#
# Everything happens in a throwaway folder with its own homenv settings, so your machine's
# homenv setup and projects are not touched. The Docker tests do start and stop the shared proxy.
set -uo pipefail

REPO="$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOMENV="$REPO/bin/homenv"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/homenv-test.XXXXXX")"
WORK="$(cd -P "$WORK" && pwd)"
export HOMENV_CONFIG="$WORK/config/config" HOMENV_NONINTERACTIVE=1 HOMENV_OPENER=true
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid
export PATH="$REPO/bin:$PATH"

DOCKER=0; ONLY=""
for a in "$@"; do case "$a" in --docker) DOCKER=1 ;; *) ONLY="$ONLY $a" ;; esac; done

PASS=0; FAIL=0; FAILED=""
pass() { PASS=$((PASS+1)); printf '  ok    %s\n' "$1"; }
fail() { FAIL=$((FAIL+1)); FAILED="$FAILED\n  - $1"; printf '  FAIL  %s\n' "$1"; [ -z "${2:-}" ] || printf '%s\n' "$2" | sed 's/^/        /' | head -20; }
# check NAME COMMAND...   passes when the command succeeds
check() { local n="$1" out; shift; if out="$("$@" 2>&1)"; then pass "$n"; else fail "$n" "$out"; fi; }
# refuses NAME COMMAND... passes when the command fails
refuses() { local n="$1" out; shift; if out="$("$@" 2>&1)"; then fail "$n (should have been refused)" "$out"; else pass "$n"; fi; }
# has NAME NEEDLE HAYSTACK
has() { case "$3" in *"$2"*) pass "$1" ;; *) fail "$1" "expected to find: $2
in: $3" ;; esac; }
lacks() { case "$3" in *"$2"*) fail "$1" "did not expect: $2" ;; *) pass "$1" ;; esac; }
is() { if [ "$2" = "$3" ]; then pass "$1"; else fail "$1" "expected: $2
     got: $3"; fi; }
group() { printf '\n%s\n' "$1"; }
# Call one of homenv's internal functions.
fn() { ( HOMENV_SOURCE_ONLY=1; . "$HOMENV"; set +e; "$@" ); }

# --- groups ---------------------------------------------------------------------------
t_basics() {
  group "basics"
  check "bin/homenv parses" bash -n "$HOMENV"
  check "install.sh parses" bash -n "$REPO/install.sh"
  local v; v="$("$HOMENV" version | awk '{ print $2 }')"
  has "plugin.json has version $v" "\"version\": \"$v\"" "$(cat "$REPO/.claude-plugin/plugin.json")"
  has "CHANGELOG has version $v" "## $v" "$(cat "$REPO/CHANGELOG.md")"
  check "help prints" "$HOMENV" help
  refuses "unknown command" "$HOMENV" frobnicate
  check "setup --yes writes settings" "$HOMENV" setup --yes
  check "templates lists" "$HOMENV" templates
  check "add lists" "$HOMENV" add
  if command -v python3 >/dev/null 2>&1; then
    check "schemas are valid JSON" python3 -c "import json,sys; [json.load(open(f)) for f in sys.argv[1:]]" "$REPO"/schema/*.json
  fi
}

t_yaml() {
  group "settings file parsing"
  local f="$WORK/y.yaml" out
  cat > "$f" <<'EOF'
project: demo   # trailing comment
routes:
  - web:3000
  - "api:4000:4100"
main: web
config:
  default:
    PLAIN: hello world      # a comment
    QUOTED: "a # not a comment"
    LITERAL: 'pa$$word ${NOPE}'
    REF: ${HOMENV_URL_WEB}/cb
    EMPTY:
    bad-key: x
  # a comment between sections
  dev:
    MEM: 512m
    API_TOKEN: abc
  prod:
    MEM: 256m
memory: 2g
check:
  - 'echo one'
EOF
  is "top-level value" "demo" "$(fn y_get "$f" project)"
  is "value after the config block" "2g" "$(fn y_get "$f" memory)"
  is "list items" "web:3000 api:4000:4100" "$(fn y_list "$f" routes | tr '\n' ' ' | sed 's/ $//')"
  is "config sections" "default dev prod" "$(fn y_env_sections "$f" | tr '\n' ' ' | sed 's/ $//')"
  out="$(fn y_env "$f" default)"
  has "plain value drops its comment" 'PLAIN="hello world"' "$out"
  has "quoted value keeps the hash" 'QUOTED="a # not a comment"' "$out"
  has "single quotes stay literal" "LITERAL='pa\$\$word \${NOPE}'" "$out"
  has "reference is kept for compose" 'REF="${HOMENV_URL_WEB}/cb"' "$out"
  has "empty value" 'EMPTY=""' "$out"
  lacks "invalid key is skipped" 'bad-key' "$out"
  lacks "other sections stay out" 'MEM' "$out"
  is "settings of one environment" 'MEM="512m" API_TOKEN="abc"' "$(fn y_env "$f" dev | tr '\n' ' ' | sed 's/ $//')"
  is "secret-looking names" "API_TOKEN " "$(fn y_env "$f" dev | fn secret_names)"
  is "a pure reference is not a secret" "" "$(printf 'DB_PASSWORD="${FROM_LOCAL}"\nPASSWORD=""\n' | fn secret_names)"
  is "sizes" "536870912" "$(fn to_bytes 512m)"

  cp "$f" "$WORK/r.yaml"; fn yaml_add_route "$WORK/r.yaml" "mail:8025" ""
  is "route appended to the list" "web:3000 api:4000:4100 mail:8025" "$(fn y_list "$WORK/r.yaml" routes | tr '\n' ' ' | sed 's/ $//')"
  is "file still reads after the edit" "2g" "$(fn y_get "$WORK/r.yaml" memory)"
  printf 'project: x\nroutes:\n  - app:3000\n' > "$WORK/r2.yaml"; fn yaml_add_route "$WORK/r2.yaml" "mail:8025" "app"
  is "main is pinned when a second route arrives" "app" "$(fn y_get "$WORK/r2.yaml" main)"
  printf 'project: x\n' > "$WORK/r3.yaml"; fn yaml_add_route "$WORK/r3.yaml" "mail:8025" ""
  is "routes list is created when missing" "mail:8025" "$(fn y_list "$WORK/r3.yaml" routes)"
}

t_templates() {
  group "templates (scaffold only)"
  local t d
  mkdir -p "$WORK/tpl"
  for t in $(fn tpl_names); do
    d="$WORK/tpl/p-$t"
    if ! "$HOMENV" new "p-$t" "$d" --template "$t" --yes >/dev/null 2>&1; then fail "new --template $t"; continue; fi
    if [ -f "$d/homenv.yaml" ] && [ -f "$d/compose.yaml" ] && [ -f "$d/compose.dev.yaml" ] && [ -f "$d/.homenv/homenv.schema.json" ] \
       && [ ! -d "$d/env" ] && ! grep -rq '__PROJECT__\|__NAME__\|__DB_SERVICE__' "$d" --exclude-dir=.git \
       && [ "$(fn y_get "$d/homenv.yaml" project)" = "p-$t" ] && grep -qx '.env' "$d/.gitignore" && [ -f "$d/.env.example" ] \
       && ! grep -q '^env:' "$d/homenv.yaml" \
       && [ -n "$(git -C "$d" log --oneline -1 2>/dev/null)" ]; then pass "new --template $t"
    else fail "new --template $t" "files missing or placeholders left in $d"; fi
  done
  refuses "new refuses a non-empty folder" "$HOMENV" new again "$WORK/tpl/p-blank" --yes
  refuses "new refuses a bad name" "$HOMENV" new Bad_Name "$WORK/tpl/bad" --yes
  refuses "new refuses an unknown template" "$HOMENV" new zz "$WORK/tpl/zz" --template nope --yes
  refuses "a library template takes no add-on" "$HOMENV" new lib "$WORK/tpl/lib" --template go-lib --db postgres --yes
  mkdir -p "$WORK/tpl/existing" && echo hi > "$WORK/tpl/existing/README.md"
  check "init adopts an existing folder" "$HOMENV" init "$WORK/tpl/existing" --yes
  is "init keeps existing files" "hi" "$(cat "$WORK/tpl/existing/README.md")"
}

t_addons() {
  group "add-ons (files only)"
  local d="$WORK/addons/proj" a out
  mkdir -p "$WORK/addons"
  "$HOMENV" new proj "$d" --template express --yes >/dev/null 2>&1 || { fail "scaffold for add-ons"; return; }
  for a in $(fn addon_names); do
    if [ "$a" = "waf" ]; then out="$(cd "$d" && "$HOMENV" add waf --to app 2>&1)"; else out="$(cd "$d" && "$HOMENV" add "$a" 2>&1)"; fi
    if [ -f "$d/compose.d/$a.yaml" ] && ! grep -q '__NAME__\|__TARGET' "$d/compose.d/$a.yaml"; then pass "add $a"; else fail "add $a" "$out"; fi
  done
  refuses "adding twice is refused" sh -c "cd '$d' && '$HOMENV' add redis"
  check "--as gives a second copy its own name" sh -c "cd '$d' && '$HOMENV' add redis --as sessions && grep -q 'redis://sessions:6379' compose.d/sessions.yaml"
  refuses "waf needs --to" sh -c "cd '$WORK/tpl/p-go-lib' && '$HOMENV' add waf"
  has "web add-ons are routed" "mailpit:8025" "$(fn y_list "$d/homenv.yaml" routes | tr '\n' ' ')"
  is "the app stays the main service" "app" "$(fn y_get "$d/homenv.yaml" main)"
  check "remove takes a service out" sh -c "cd '$d' && '$HOMENV' remove mailpit && [ ! -f compose.d/mailpit.yaml ]"
  lacks "remove drops its route" "mailpit" "$(fn y_list "$d/homenv.yaml" routes | tr '\n' ' ')"
  refuses "remove refuses what was never added" sh -c "cd '$d' && '$HOMENV' remove app"
}

t_env() {
  group "settings and variables (no containers)"
  local d="$WORK/envp" out
  "$HOMENV" new envp "$d" --template express --yes >/dev/null 2>&1 || { fail "scaffold for env"; return; }
  printf 'PUBLIC_NAME=demo\n' > "$d/.env"
  printf 'DEV_ONLY=1\n' > "$d/.env.dev"
  printf 'PROD_ONLY=1\n' > "$d/.env.prod"
  printf 'API_TOKEN=private\n' > "$d/.env.local"
  out="$(cd "$d" && "$HOMENV" env dev 2>&1)"
  has "env shows the settings with their values" "APP_MEM = 512m" "$out"
  has "env lists .env" "PUBLIC_NAME" "$out"
  has "env lists .env.dev" "DEV_ONLY" "$out"
  has "env lists .env.local names" "API_TOKEN" "$out"
  lacks "env never shows variable values" "private" "$out"
  lacks "dev does not read .env.prod" "PROD_ONLY" "$out"
  out="$(cd "$d" && "$HOMENV" env prod 2>&1)"
  has "prod reads .env.prod" "PROD_ONLY" "$out"
  has "prod has its own settings" "APP_MEM = 256m" "$out"
  is "dotenv files are git-ignored" "" "$(git -C "$d" status --porcelain)"
  printf 'env_files: false\n' >> "$d/homenv.yaml"
  lacks "env_files: false ignores .env" "PUBLIC_NAME" "$(cd "$d" && "$HOMENV" env dev 2>&1)"
  has "url prints the address" "http://localhost:3000" "$(cd "$d" && "$HOMENV" url 2>&1)"
}

t_envs() {
  group "extra environments (no containers)"
  local d="$WORK/envs" out
  "$HOMENV" new envs "$d" --template express --yes >/dev/null 2>&1 || { fail "scaffold for environments"; return; }
  is "a new project maps prod to main" "main" "$(fn y_map "$d/homenv.yaml" branches prod)"
  out="$(cd "$d" && "$HOMENV" env add staging 2>&1)"
  has "env add reports the address" "http://envs-staging.localhost" "$out"
  check "env add writes the compose file" test -f "$d/compose.staging.yaml"
  is "env add copies the settings of prod" 'APP_MEM="256m" APP_CPUS="1"' "$(fn y_env "$d/homenv.yaml" staging | tr '\n' ' ' | sed 's/ $//')"
  is "env add ties it to a branch" "staging" "$(fn y_map "$d/homenv.yaml" branches staging)"
  check "env add creates the branch" git -C "$d" rev-parse --verify --quiet refs/heads/staging
  is "the rest of homenv.yaml is intact" "app:3000" "$(fn y_list "$d/homenv.yaml" routes)"
  has "check commands survive" "homenv build prod" "$(fn y_list "$d/homenv.yaml" check)"
  out="$(cd "$d" && "$HOMENV" env add qa --live --like dev 2>&1)"
  has "a live environment runs the working tree" "your working tree" "$out"
  is "a live environment has no branch" "" "$(fn y_map "$d/homenv.yaml" branches qa)"
  check "env add --branch" sh -c "cd '$d' && '$HOMENV' env add demo --branch main"
  is "--branch is recorded" "main" "$(fn y_map "$d/homenv.yaml" branches demo)"
  out="$(cd "$d" && "$HOMENV" env list 2>&1)"
  has "env list shows the branch" "the committed 'staging' branch" "$out"
  has "env list shows live ones" "qa " "$out"
  has "env shows what an environment runs" "the committed 'staging' branch" "$(cd "$d" && "$HOMENV" env staging 2>&1)"
  refuses "env add refuses a duplicate" sh -c "cd '$d' && '$HOMENV' env add staging"
  refuses "env add refuses a bad name" sh -c "cd '$d' && '$HOMENV' env add My-Env"
  refuses "env add refuses --live with --branch" sh -c "cd '$d' && '$HOMENV' env add x --live --branch main"
  refuses "env remove needs --yes without a terminal" sh -c "cd '$d' && '$HOMENV' env remove qa"
  check "env remove" sh -c "cd '$d' && '$HOMENV' env remove staging --yes"
  check "env remove deletes the compose file" test ! -e "$d/compose.staging.yaml"
  is "env remove drops the settings" "" "$(fn y_env "$d/homenv.yaml" staging)"
  is "env remove drops the branch line" "" "$(fn y_map "$d/homenv.yaml" branches staging)"
  is "other environments are kept" "main" "$(fn y_map "$d/homenv.yaml" branches demo)"
  is "other settings are kept" 'APP_MEM="512m" APP_CPUS="1"' "$(fn y_env "$d/homenv.yaml" qa | tr '\n' ' ' | sed 's/ $//')"
  refuses "dev cannot be removed" sh -c "cd '$d' && '$HOMENV' env remove dev --yes"
  refuses "share was renamed" sh -c "cd '$d' && '$HOMENV' share"
  refuses "publish rejects an unknown provider" sh -c "cd '$d' && '$HOMENV' publish dev --via carrier-pigeon"
  refuses "deploy --push needs a registry" sh -c "cd '$d' && '$HOMENV' deploy prod --push"
}

t_completion() {
  group "shell completion"
  check "bash script parses" sh -c "'$HOMENV' completion bash | bash -n"
  local out
  out="$(bash -c 'eval "$("'"$HOMENV"'" completion bash)"; COMP_WORDS=(homenv pub); COMP_CWORD=1; _homenv; echo "${COMPREPLY[*]}"')"
  is "completes a command name" "publish" "$out"
  out="$(cd "$WORK/tpl/p-express" 2>/dev/null && bash -c 'eval "$(homenv completion bash)"; COMP_WORDS=(homenv up ""); COMP_CWORD=2; _homenv; echo "${COMPREPLY[*]}"')"
  has "completes environments" "dev prod" "$out"
  if command -v zsh >/dev/null 2>&1; then
    check "zsh script loads" zsh -fc "eval \"\$('$HOMENV' completion zsh)\" && whence _homenv >/dev/null"
  fi
  refuses "completion needs a shell name" "$HOMENV" completion
}

t_docker() {
  group "a real project in Docker"
  if ! docker info >/dev/null 2>&1; then fail "Docker is not running"; return; fi
  local d="$WORK/live" out port
  "$HOMENV" new live "$d" --template express --db postgres --yes >/dev/null 2>&1 || { fail "scaffold"; return; }
  cd "$d" || return
  printf 'GREETING=hello there\nSHARED=base\n' > .env
  printf 'SHARED=dev\n' > .env.dev
  printf 'SHARED=prod\n' > .env.prod
  printf '%s\n' 'POSTGRES_PASSWORD=fromlocal' "API_TOKEN='s3\$cret'" > .env.local
  check "validate passes" "$HOMENV" validate
  out="$("$HOMENV" up dev --timeout 300 2>&1)" && pass "up dev" || { fail "up dev" "$(printf '%s' "$out" | tail -15)"; "$HOMENV" destroy --yes --data >/dev/null 2>&1; cd "$REPO"; return; }
  has "up waits until the app answers" "Ready." "$out"
  port="$("$HOMENV" url dev | awk -F'\t' '{ print $NF }' | head -1)"
  is "the app answers on its port" "200" "$(curl -s -o /dev/null -m 10 -w '%{http_code}' "$port/")"
  if [ "$(fn global_port)" = "80" ]; then
    is "the app answers on its name" "200" "$(curl -s -o /dev/null -m 10 -w '%{http_code}' --resolve live-dev.localhost:80:127.0.0.1 http://live-dev.localhost/)"
  fi
  out="$("$HOMENV" exec app sh -c 'echo "$GREETING|$SHARED|$API_TOKEN|$HOMENV_ENV|$DATABASE_URL"' 2>&1)"
  is ".env variables reach the container" 'hello there|dev|s3$cret|dev|postgres://app:fromlocal@postgres:5432/app' "$out"
  is "settings are not passed into the container" "unset" "$("$HOMENV" exec app sh -c 'echo "${APP_MEM:-unset}"' 2>&1)"
  is "settings do size the container" "536870912" "$(docker inspect -f '{{.HostConfig.Memory}}' live-dev-app-1 2>&1)"
  has "status --json" '"service":"app","state":"running"' "$("$HOMENV" status dev --json 2>&1)"
  has "list shows it" "live-dev" "$("$HOMENV" list 2>&1)"
  check "db dump" "$HOMENV" db dump dev --out "$WORK/dump.sql"
  check "db restore" "$HOMENV" db restore dev "$WORK/dump.sql" --yes
  refuses "db restore needs --yes" "$HOMENV" db restore dev "$WORK/dump.sql"
  check "open" "$HOMENV" open dev
  check "add redis" "$HOMENV" add redis
  check "up again with the new service" "$HOMENV" up dev --timeout 300
  is "the new service is wired in" "redis://redis:6379" "$("$HOMENV" exec app sh -c 'echo $REDIS_URL' 2>&1)"
  awk '/^config:/ { print; print "  default:"; print "    STRIPE_SECRET_KEY: sk_live_x"; next } { print }' homenv.yaml > h.tmp && cp homenv.yaml h.bak && mv h.tmp homenv.yaml
  refuses "validate refuses a secret in homenv.yaml" "$HOMENV" validate dev
  mv h.bak homenv.yaml
  git add -A >/dev/null 2>&1; git commit -qm work >/dev/null 2>&1; git branch -f main dev >/dev/null 2>&1
  check "up prod (built from the main branch)" "$HOMENV" up prod --timeout 300
  is "prod gets its own variables" "prod|prod" "$("$HOMENV" exec --env prod app sh -c 'echo "$HOMENV_ENV|$SHARED"' 2>&1)"
  is "prod gets its own settings" "268435456" "$(docker inspect -f '{{.HostConfig.Memory}}' live-prod-app-1 2>&1)"
  check "db copy prod dev" "$HOMENV" db copy prod dev --yes
  # a third environment, built from its own branch
  check "env add staging" "$HOMENV" env add staging
  refuses "staging waits for its branch to have the files" "$HOMENV" up staging --timeout 60
  git add -A >/dev/null 2>&1; git commit -qm staging >/dev/null 2>&1; git branch -f staging dev >/dev/null 2>&1
  check "up staging (built from the staging branch)" "$HOMENV" up staging --timeout 300
  out="$("$HOMENV" url staging 2>&1)"
  has "staging gets its own domain name" "live-staging.localhost" "$out"
  port="$(printf '%s\n' "$out" | grep -Eo 'localhost:[0-9]+' | head -1 | cut -d: -f2)"
  is "staging answers" "200" "$(curl -s -o /dev/null -w '%{http_code}' "http://localhost:$port/")"
  is "staging knows its name" "staging" "$("$HOMENV" exec --env staging app sh -c 'echo "$HOMENV_ENV"' 2>&1)"
  check "env remove staging" "$HOMENV" env remove staging --yes
  is "its containers are gone" "0" "$(docker ps -aq --filter label=com.docker.compose.project=live-staging | wc -l | tr -d ' ')"
  # deploy: images and a bundle that run without homenv
  check "deploy prod" "$HOMENV" deploy prod --tag t1 --save
  check "the image exists" docker image inspect live:t1
  has "the prod image holds the code" "package.json" "$(docker run --rm live:t1 ls /app 2>&1)"
  check "the bundle has its files" sh -c "test -s .homenv/deploy/prod/compose.yaml && test -s .homenv/deploy/prod/.env && test -s .homenv/deploy/prod/images.tar.gz"
  has "the bundle uses the image" "image: live:t1" "$(cat .homenv/deploy/prod/compose.yaml)"
  lacks "the bundle has no build step" "build:" "$(cat .homenv/deploy/prod/compose.yaml)"
  lacks "the bundle copies no variable values" "fromlocal" "$(cat .homenv/deploy/prod/.env)"
  has "the bundle lists the variable names" "# API_TOKEN=" "$(cat .homenv/deploy/prod/.env)"
  check "the bundle is a valid compose project" docker compose --project-directory .homenv/deploy/prod -f .homenv/deploy/prod/compose.yaml config -q
  check "deploy dev" "$HOMENV" deploy dev
  has "the dev image holds the code too" "package.json" "$(docker run --rm live:dev ls /app 2>&1)"
  lacks "the dev bundle does not mount the project" "source: ." "$(cat .homenv/deploy/dev/compose.yaml)"
  check "stop" "$HOMENV" stop dev
  check "destroy" "$HOMENV" destroy --yes --data
  is "nothing is left behind" "0" "$(docker ps -aq --filter label=homenv.project=live | wc -l | tr -d ' ')"
  is "deploy images are removed too" "" "$(docker images -q live:t1 live:dev 2>/dev/null)"
  cd "$REPO" || true
}

t_compose() {
  group "every template and add-on resolves in Docker Compose"
  if ! docker info >/dev/null 2>&1; then fail "Docker is not running"; return; fi
  local t d
  [ -d "$WORK/tpl" ] || t_templates >/dev/null
  for t in $(fn tpl_names); do
    d="$WORK/tpl/p-$t"; [ -d "$d" ] || continue
    check "validate $t" sh -c "cd '$d' && '$HOMENV' validate"
  done
  [ -d "$WORK/addons/proj" ] || t_addons >/dev/null
  printf 'memory: 16g\n' >> "$WORK/addons/proj/homenv.yaml"
  check "validate a project with every add-on" sh -c "cd '$WORK/addons/proj' && '$HOMENV' validate dev"
}

# --- run --------------------------------------------------------------------------------
GROUPS_FAST="basics yaml templates addons env envs completion"
GROUPS_DOCKER="compose docker"
run="$ONLY"
if [ -z "$run" ]; then run="$GROUPS_FAST"; [ "$DOCKER" -eq 0 ] || run="$run $GROUPS_DOCKER"; fi
"$HOMENV" setup --yes >/dev/null 2>&1
for g in $run; do
  if declare -F "t_$g" >/dev/null; then "t_$g"; else fail "no test group named '$g' (have: $GROUPS_FAST $GROUPS_DOCKER)"; fi
done

rm -rf "${WORK:?}"
printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
if [ "$FAIL" -gt 0 ]; then printf 'Failed:%b\n' "$FAILED"; exit 1; fi
