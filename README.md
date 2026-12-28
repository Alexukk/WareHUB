# WareHub Lite

Simple warehouse inventory web app made for an Operating Systems course project. Built with Apache 2 (`mod_cgid`), Bash CGI scripts, MariaDB, `ncat`, and a FIFO background worker.

## How it works

- `www/` — static HTML pages (`index.html`, `about.html`, `add.html`, `move.html`).
- `cgi-bin/` — Bash CGI scripts for listing, adding, moving, deleting products, viewing alerts, and checking server status.
- `lib/common.sh` — shared helpers (HTML layout, escaping, `QUERY_STRING` parsing, and the `db_query` wrapper).
- `daemon/` — `dbd.sh` and `handler.sh` run a local TCP daemon on `127.0.0.1:7000` using `ncat`. Apache (`www-data`) cannot read `/opt/warehouse/db.cnf`, so all SQL goes through the daemon.
- `scripts/worker.sh` — listens on `/opt/warehouse/run/events.fifo` and writes `LOW_STOCK` events to `alerts.log` using `flock`.
- `cgi-bin/move.sh` — uses an atomic `UPDATE ... WHERE qty >= N` plus `ROW_COUNT()` to avoid race conditions on concurrent requests, and pushes low-stock events to the FIFO with a 1s timeout.
- `scripts/` — `deploy.sh`, `start.sh`, `stop.sh`, `demo.sh`, plus basic system scripts (`report.sh`, `backup.sh`, `check_hosts.sh`).

## Setup (Ubuntu)

Install packages and enable CGI:

```bash
sudo apt update
sudo apt install -y apache2 mariadb-server ncat
sudo a2enmod cgid
sudo systemctl restart apache2 mariadb
```

Create the database, seed data, and the `wh` user:

```bash
sudo mysql < sql/schema.sql
sudo mysql warehouse < sql/seed.sql
sudo mysql -e "CREATE USER IF NOT EXISTS 'wh'@'localhost' IDENTIFIED BY 'YOUR_PASSWORD'; GRANT SELECT, INSERT, UPDATE, DELETE ON warehouse.* TO 'wh'@'localhost'; FLUSH PRIVILEGES;"
```

Add credentials outside the repo at `/opt/warehouse/db.cnf`:

```bash
sudo mkdir -p /opt/warehouse
sudo tee /opt/warehouse/db.cnf > /dev/null << 'EOF'
[client]
user=wh
password=YOUR_PASSWORD
database=warehouse
EOF
sudo chown "$USER":"$USER" /opt/warehouse/db.cnf
sudo chmod 600 /opt/warehouse/db.cnf
```

## Run

```bash
chmod +x scripts/*.sh daemon/*.sh cgi-bin/*.sh
./scripts/deploy.sh
./scripts/start.sh
```

Open `http://localhost/` in a browser.

To stop the daemon and worker:

```bash
./scripts/stop.sh
```

## Demo / Verification

Runs port checks, daemon credential isolation check, SQL injection whitelist check, 20-request concurrency test, and prints the last lines of `alerts.log`:

```bash
./scripts/demo.sh
```