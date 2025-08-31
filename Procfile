web: cd backend && gunicorn servicesbladi.wsgi:application --bind 0.0.0.0:$PORT --workers 4 --timeout 120
release: cd backend && python manage.py migrate && python manage.py createcachetable --noinput && python manage.py collectstatic --noinput
