# ── Telegram Ad Bot — production image ───────────────────────────────────────
FROM python:3.11-slim

# Don't write .pyc files; flush logs immediately (important for Railway logs)
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    DB_PATH=/data/ad_bot.db

WORKDIR /app

# Install dependencies first (better layer caching)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the application code
COPY . .

# Make sure the data directory exists. On Railway, attach a Volume and mount
# it at /data — the SQLite DB + session persist there across redeploys.
#
# IMPORTANT: we intentionally run as ROOT and do NOT declare `VOLUME ["/data"]`.
# Railway mounts the attached volume as root-owned at RUNTIME, which overrides
# any build-time `chown`. Running as a non-root user therefore crashes with
# "sqlite3.OperationalError: unable to open database file". Running as root
# (the default) is the simplest reliable fix and is fine on Railway.
RUN mkdir -p /data

# Headless worker — no exposed port needed.
CMD ["python", "main.py"]
