#!/usr/bin/env bash
set -e

echo "Waiting for postgres to connect ..."

# Wait for the database to be up and ready, if not ready, then sleep for 5 seconds
while ! nc -z db 5432; do
    sleep 5
done

echo "PostgreSQL is active"

python manage.py makemigrations
python manage.py migrate

python manage.py shell <<EOF
from django.contrib.auth import get_user_model

User = get_user_model()

if not User.objects.filter(username="${SUPERUSER_NAME}").exists():
    User.objects.create_superuser(
        username="${SUPERUSER_NAME}",
        email="${SUPERUSER_EMAIL}",
        password="${SUPERUSER_PASSWORD}"
    )
EOF

python manage.py collectstatic --noinput

echo "Postgresql migrations finished"

gunicorn tsa_app.wsgi:application --bind 0.0.0.0:8000 --workers 4
