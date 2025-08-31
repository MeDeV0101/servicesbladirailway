# Gunicorn configuration for production deployment
import multiprocessing
import os

# Server socket - Railway will provide PORT environment variable
bind = f"0.0.0.0:{os.environ.get('PORT', 8000)}"
backlog = 2048

# Worker processes
workers = multiprocessing.cpu_count() * 2 + 1
worker_class = "sync"
worker_connections = 1000
timeout = 120
keepalive = 60
max_requests = 1000
max_requests_jitter = 50

# Logging - use stdout/stderr for Railway
accesslog = "-"
errorlog = "-"
loglevel = "info"
access_log_format = '%(h)s %(l)s %(u)s %(t)s "%(r)s" %(s)s %(b)s "%(f)s" "%(a)s"'

# Process naming
proc_name = "servicesbladi_gunicorn"

# Server mechanics
daemon = False
user = None
group = None
tmp_upload_dir = None

# SSL - handled by Railway
keyfile = None
certfile = None
