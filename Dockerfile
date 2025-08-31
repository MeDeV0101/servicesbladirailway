# Use official Python runtime as the base image
FROM python:3.11-slim

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PORT=8000

# Set work directory
WORKDIR /app

# Install system dependencies
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        postgresql-client \
        libpq-dev \
        gcc \
        libc6-dev \
        libffi-dev \
        libjpeg-dev \
        libpng-dev \
        libwebp-dev \
        libxml2-dev \
        libxslt-dev \
        zlib1g-dev \
        pkg-config \
        build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first for better caching
COPY requirements.txt /app/
RUN pip install --no-cache-dir -r requirements.txt

# Copy project files
COPY . /app/

# Create necessary directories
RUN mkdir -p /app/backend/logs /app/backend/staticfiles /app/backend/media

# Set working directory to backend for Django commands
WORKDIR /app/backend

# Collect static files (this will be done in release phase, but good for fallback)
RUN python manage.py collectstatic --noinput || echo "Collectstatic failed, will retry in release phase"

# Expose port
EXPOSE $PORT

# Default command (will be overridden by Procfile)
CMD gunicorn servicesbladi.wsgi:application --bind 0.0.0.0:$PORT --workers 4 --timeout 120
