# Rails + MySQL + Hotwire - Dockerized Development Starter

A complete, opinionated development environment for a full-stack Rails app:

| Piece          | What it is                                              |
|----------------|---------------------------------------------------------|
| **Rails 8**    | Ruby on Rails (the whole backend + server-rendered UI)  |
| **MySQL 8.4**  | The database, running in its own container              |
| **Hotwire**    | Turbo + Stimulus - dynamic UI behaviour with **no Node.js, no TypeScript, no JavaScript build step** (plain JS files served through Importmaps) |
| **PHPMyAdmin** | A web GUI for browsing/editing the database             |
| **Docker**     | Everything runs in containers so your machine only needs Docker |

## Prerequisites

1. **Docker Desktop** (or Docker Engine + Compose plugin) - <https://docs.docker.com/get-docker/>
   Check it works: `docker --version` and `docker compose version`
2. **Git** - <https://git-scm.com/downloads>
3. That's it. No Ruby, MySQL or Node installation needed on your machine.

## Getting started

```bash
# 1. Clone the repo
git clone <repo-url> && cd <repo>

# 2. Create your local environment file (copied from the template;
#    .env is gitignored, so your values never get committed)
cp .env.example .env

# 3. Build the images and start the stack
docker compose up --build
```

The first run takes a few minutes (images are built and gems installed). You are done when `docker compose ps` shows all three services **Up**:

```
NAME                   STATUS                PORTS
rails_dev_db           Up (healthy)          3306/tcp, 33060/tcp (private network only)
rails_dev_phpmyadmin   Up                    0.0.0.0:8080->80/tcp
rails_dev_web          Up (healthy)          0.0.0.0:3000->3000/tcp
```

## What to open

| URL                        | What you get |
|----------------------------|--------------|
| <http://localhost:3000>    | The Rails welcome page (shows the live stack + working **Stimulus** and **Turbo** demos) |
| <http://localhost:8080>    | PHPMyAdmin - log in with user `rails_dev`, password `rails_dev` (see `.env`) |
| <http://localhost:3000/up> | Health check endpoint (returns 200 when the app is alive) |

> **Note:** the database port `3306` is **not** published to your machine on purpose - the app talks to MySQL over the private Docker network. Use PHPMyAdmin for database access.

## Where everything lives

```
├── app/
│   ├── controllers/   # HTTP request handling (Ruby)
│   ├── models/        # Database-backed classes (Ruby)
│   ├── views/         # Server-rendered HTML (ERB templates)
│   ├── javascript/    # Plain JavaScript, including Stimulus controllers/
│   │   └── controllers/   # (no bundler - files are served directly)
│   └── assets/
│       └── stylesheets/   # CSS (served by Propshaft)
├── config/            # Rails configuration (routes, database, environments)
├── db/                # seeds.rb (schema is generated from migrations)
├── spec/              # RSpec tests (requests, models, ...)
├── Gemfile            # Gem declarations (live-mounted into the Rails container)
├── Gemfile.lock       # Locked versions (`bundle install` in the container updates it in place)
├── docker-compose.yml # The whole stack: rails + db + phpmyadmin
├── Dockerfile         # The Rails app image (Ruby 3.4 + gems)
└── .env.example       # Template for your local .env (credentials, ports)
```

## Running the tests

The test framework is **RSpec** (not Minitest):

```bash
docker compose exec rails bundle exec rspec            # run everything
docker compose exec rails bundle exec rspec spec/requests/welcome_spec.rb   # one file
```

Tests run against a **separate** `rails_dev_test` database. On a fresh database
volume the one-time init script in `db-init/` creates it and grants the app user
access, so the suite runs out of the box - no manual setup needed.

## Making changes (the workflow)

1. **Edit code in your editor** (any editor works - VS Code, Neovim, Sublime, ...).
   The Rails container watches the mounted folders and **reloads automatically** -
   save a file, refresh the browser, see your change. No restart needed.
2. **Generate code with Rails generators** (run inside the container):
   ```bash
   docker compose exec rails bin/rails g model Book title:string author:string pages:integer
   docker compose exec rails bin/rails db:migrate      # apply the migration to MySQL
   docker compose exec rails bin/rails g controller Books index show
   ```
3. **Check your work**:
   ```bash
   docker compose exec rails bin/rails runner 'puts Book.count'   # quick Ruby check
   docker compose exec rails bundle exec rspec                    # run the tests
   ```
4. **Add a Stimulus controller** (e.g. a click-counter):
   ```bash
   docker compose exec rails bin/rails g stimulus counter
   # -> app/javascript/controllers/counter_controller.js
   # wire it up in your view:  data-controller="counter" data-action="click->counter#doSomething"
   ```
   See `app/javascript/controllers/counter_controller.js` for a working example.
5. **Add or remove a gem**: edit `Gemfile`, then install it inside the
   container - this also updates `Gemfile.lock` in place right next to it on
   disk (keeping the pinned versions of the other gems):
   ```bash
   docker compose exec rails bundle install
   docker compose restart rails
   ```
   Commit **both** `Gemfile` and `Gemfile.lock`. (Optional: bake the new
   gem set into the image with `docker compose up -d --build rails` so a
   fresh clone of the repo starts with it.)
6. **Commit & push** your changes with git as usual.

## Useful commands

```bash
docker compose ps                       # service status
docker compose logs -f rails            # follow the app log
docker compose exec rails bin/rails c   # interactive Rails console
docker compose exec rails bin/rails db:migrate
# start / stop / restart
docker compose up -d                    # start (uses existing images)
docker compose down                     # stop (database data is kept in a Docker volume)
docker compose down -v                  # stop AND DELETE the database (careful!)
```

## Troubleshooting

**Port 3000 (or 8080) is already in use on my machine**
Edit your `.env` (NOT `.env.example`):
```
RAILS_HTTP_PORT=3001     # app now on http://localhost:3001
PMA_HTTP_PORT=8081       # PHPMyAdmin now on http://localhost:8081
```
then `docker compose up -d --force-recreate rails phpmyadmin`.

**"A server is already running" when starting Rails**
A stale PID file from a previous crash is confusing Puma. Our container entrypoint
removes it automatically - if you hit this, just `docker compose restart rails`.

**Database changes not visible / "database doesn't exist"**
- Check the service is healthy: `docker compose ps`
- Re-prepare the database: `docker compose exec rails bin/rails db:prepare`
- The data lives in the Docker volume `rails_dev_db_data`; `docker compose down -v`
  deletes it (that is the only way to get a truly fresh database).

**The app works in the terminal but not in the browser**
- Confirm the port: `docker compose ps` shows the public mapping (e.g. `0.0.0.0:3000->3000`).
- Open the URL shown there (e.g. `http://localhost:3000`, or your custom port).

**I changed `.env` but nothing changed**
Environment variables are read when the container starts:
`docker compose up -d --force-recreate` (or `docker compose restart` after a `down`/`up`).

**Container fails to create with "not a directory"**
The `Gemfile` or `Gemfile.lock` file is missing from your checkout - a file
mount whose host file does not exist silently becomes a directory, and the
container refuses to start. Restore the file and start again:
```bash
git restore Gemfile Gemfile.lock   # whatever `git status` shows as deleted
docker compose up -d
```

**The app won't start after adding/removing a gem**
Your `Gemfile`/`Gemfile.lock` are live-mounted, but the gems were installed
at image build time - after a container recreation they can be out of sync.
The container entrypoint runs `bundle check` (falling back to `bundle
install`) and normally self-heals on the next start; if it still fails (a
typo, or a gem that cannot be installed), read the bundler error, fix the
`Gemfile`, and recreate the container:
```bash
docker compose logs rails                      # find the bundler error
docker compose up -d --force-recreate rails
```

## What is (not) included

- **No Node.js, no npm, no TypeScript, no webpack/esbuild.** The JavaScript that makes
  pages interactive is plain ES modules served by Importmaps + Propshaft. If you find
  a `package.json` or `node_modules/` directory, you are in the wrong project. :)
- Skipped Rails frameworks: Active Storage, Action Cable, Action Mailer,
  Action Mailbox, Action Text, and the Solid gems. (They can be added later with
  `bundle add activestorage` etc., if a feature needs them.)
- Testing framework: **RSpec** (Minitest was skipped).

## Questions?

- Rails guides: <https://guides.rubyonrails.org/>
- Hotwire (Turbo/Stimulus) docs: <https://hotwired.dev/>
- Check the logs: `docker compose logs -f rails`

