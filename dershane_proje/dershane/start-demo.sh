#!/bin/sh
set -eu

export DERSHANE_PUBLIC_DEMO=1
export DERSHANE_DEBUG=0

attempt=1
until python manage.py migrate --noinput; do
    if [ "$attempt" -ge 4 ]; then
        exit 1
    fi
    attempt=$((attempt + 1))
    sleep 5
done
python manage.py publish_demo_data
exec gunicorn --bind "0.0.0.0:${PORT:-10000}" --workers 1 --threads 4 --timeout 75 dershane.wsgi:application
