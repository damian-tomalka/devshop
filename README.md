# devshop
Projekt zaliczeniowy DevOps, WSZiB 2026/27 (grupa 1K433-PO).
Flask + gunicorn, PostgreSQL 16, Nginx; Docker Compose.

## Uruchomienie
```bash
cp .env.example .env
docker compose up -d --build
curl -i localhost:8080/health
```
Na zewnątrz dostępny jest tylko Nginx (port 8080). Sieci: `front_net` (nginx, app), `back_net` (app, db).

## Testy i lint
```bash
pip install -r app/requirements-dev.txt
cd app && pytest && ruff check . && ruff format --check .
```
