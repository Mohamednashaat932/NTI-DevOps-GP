# Task 1: Run the stack locally

Requirements: Docker and Docker Compose.

~~~bash
cp .env.example .env   # set DB_USER, DB_PASSWORD, DB_NAME
docker compose up -d --build
curl localhost:3000/db-check
~~~

Stop with `docker compose down` (adding `-v` also deletes the database data).

## Design choices
- **Gunicorn, 2 workers:** a small start for a small instance; (2 x CPU) + 1 is the usual upper guideline.
- **Container and load balancer health check: `/healthz`.** With `/db-check`, a short database outage would mark every instance unhealthy at once and could get them all replaced.
- **Monitoring: `/db-check`,** to alert when the database is unreachable.
- **Image:** slim base, dependencies layer cached, non-root user, `.dockerignore` keeps `.env` out.
- **Data:** named volume `pgdata`.
- **CI:** GitHub Actions runs ruff, hadolint and the image build on every push.

## Evidence
The app has no write endpoint, so persistence is tested with `psql`.
~~~
$ docker compose up -d
 Container nti-devops-gp-db-1  Running
 Container nti-devops-gp-app-1  Running
 Container nti-devops-gp-db-1  Waiting
 Container nti-devops-gp-db-1  Healthy

$ curl -s -w  [HTTP %{http_code}] localhost:3000/db-check
DB connection successful: 2026-12-13 09:23:21.570338+00:00 [HTTP 200]
$ docker compose stop db
 Container nti-devops-gp-db-1  Stopping
 Container nti-devops-gp-db-1  Stopped

$ curl -s -w  [HTTP %{http_code}] localhost:3000/db-check
Database connection failed [HTTP 500]
$ curl -s -w  [HTTP %{http_code}] localhost:3000/healthz
OK [HTTP 200]
$ docker compose start db
 Container nti-devops-gp-db-1  Starting
 Container nti-devops-gp-db-1  Started

$ curl -s -w  [HTTP %{http_code}] localhost:3000/db-check
Database connection failed [HTTP 500]
$ q CREATE TABLE IF NOT EXISTS proof(id int); INSERT INTO proof VALUES (1);
CREATE TABLE
INSERT 0 1

$ docker compose down
 Container nti-devops-gp-app-1  Stopping
 Container nti-devops-gp-app-1  Stopped
 Container nti-devops-gp-app-1  Removing
 Container nti-devops-gp-app-1  Removed
 Container nti-devops-gp-db-1  Stopping
 Container nti-devops-gp-db-1  Stopped
 Container nti-devops-gp-db-1  Removing
 Container nti-devops-gp-db-1  Removed
 Network nti-devops-gp_default  Removing
 Network nti-devops-gp_default  Removed

$ docker compose up -d
 Network nti-devops-gp_default  Creating
 Network nti-devops-gp_default  Created
 Container nti-devops-gp-db-1  Creating
 Container nti-devops-gp-db-1  Created
 Container nti-devops-gp-app-1  Creating
 Container nti-devops-gp-app-1  Created
 Container nti-devops-gp-db-1  Starting
 Container nti-devops-gp-db-1  Started
 Container nti-devops-gp-db-1  Waiting
 Container nti-devops-gp-db-1  Healthy
 Container nti-devops-gp-app-1  Starting
 Container nti-devops-gp-app-1  Started

$ q SELECT * FROM proof;
 id 
----
  1
(1 row)


$ docker compose exec -T app ls -A /app
app.py
db.py
requirements.txt

~~~
