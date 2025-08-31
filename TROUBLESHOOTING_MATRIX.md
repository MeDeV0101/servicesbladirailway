# 🔧 Railway Deployment Troubleshooting Matrix

## 🚨 Critical Errors & Solutions

| Error Type | Symptoms | Root Cause | Solution |
|------------|----------|------------|----------|
| **DisallowedHost** | `DisallowedHost at /` | Railway domain not in ALLOWED_HOSTS | Add `*.up.railway.app` to ALLOWED_HOSTS in settings.py |
| **CSRF Failure** | `CSRF verification failed` | Railway domain not trusted | Add `https://*.up.railway.app` to CSRF_TRUSTED_ORIGINS |
| **Static Files 404** | CSS/JS not loading | Collectstatic failed or WhiteNoise misconfigured | Check WhiteNoise in MIDDLEWARE, run collectstatic manually |
| **Database Connection** | `No such table` or connection errors | PostgreSQL not connected or migrations not run | Verify DATABASE_URL is set, run migrations |
| **Import Errors** | `ModuleNotFoundError` | Missing dependencies | Check requirements.txt has all packages |
| **Build Failures** | Docker build fails | Missing system dependencies | Add required packages to Dockerfile |

## 🔍 Diagnostic Commands

### Check Railway Service Status
```bash
# In Railway dashboard → Service → Logs
# Look for these success indicators:
✅ "Gunicorn started successfully"
✅ "Migrations applied successfully"  
✅ "Static files collected"
✅ "Server started at 0.0.0.0:8000"
```

### Test Database Connection
```bash
# In Railway terminal or locally with DATABASE_URL
cd backend && python manage.py dbshell
# Should connect without errors
```

### Validate Django Configuration
```bash
cd backend && python manage.py check --deploy
# Should show no critical errors
```

### Test Static Files
```bash
cd backend && python manage.py collectstatic --noinput --dry-run
# Should list all static files to be collected
```

## 🐛 Common Build Issues

### Docker Build Fails

**Symptoms:**
- Build stops during `pip install`
- Missing system libraries errors
- Out of memory errors

**Solutions:**
```dockerfile
# Add to Dockerfile if missing:
RUN apt-get update && apt-get install -y \
    postgresql-client \
    libpq-dev \
    gcc \
    python3-dev
```

### Python Package Installation Fails

**Symptoms:**
- `pip install` fails for specific packages
- Compilation errors during build

**Common Fixes:**
```txt
# In requirements.txt, use binary versions:
psycopg2-binary==2.9.10  # instead of psycopg2
Pillow==11.2.1           # ensure correct version
```

## 🗄️ Database Migration Issues

### Migrations Fail

**Symptoms:**
- `python manage.py migrate` fails
- "relation does not exist" errors
- Inconsistent migration state

**Solutions:**
1. Check migration order:
```bash
cd backend && python manage.py showmigrations
```

2. Reset migrations (last resort):
```bash
# Backup data first!
cd backend && python manage.py migrate --fake-initial
```

3. Create missing migrations:
```bash
cd backend && python manage.py makemigrations
cd backend && python manage.py migrate
```

### Database Schema Issues

**Symptoms:**
- Model changes not reflected
- Foreign key constraints fail

**Solutions:**
```bash
# Generate new migrations
cd backend && python manage.py makemigrations --empty app_name
# Edit migration file as needed
cd backend && python manage.py migrate
```

## 🔒 Security & Environment Issues

### Secret Key Errors

**Symptoms:**
- `ImproperlyConfigured: The SECRET_KEY setting must not be empty`

**Solution:**
```bash
# Generate new secret key
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
# Set as SECRET_KEY environment variable in Railway
```

### Environment Variables Not Set

**Symptoms:**
- Settings use default values
- Database connection fails
- Email sending fails

**Solution:**
Check Railway dashboard → Service → Variables:
```
✅ DJANGO_SETTINGS_MODULE=servicesbladi.settings
✅ SECRET_KEY=[generated-key]
✅ DEBUG=False
✅ DATABASE_URL=[auto-set-by-railway]
```

## 📁 Static Files Troubleshooting

### WhiteNoise Issues

**Symptoms:**
- Static files return 404
- CSS/JS not loading
- Admin panel unstyled

**Solutions:**
1. Verify WhiteNoise configuration:
```python
# In settings.py MIDDLEWARE:
'whitenoise.middleware.WhiteNoiseMiddleware',  # After SecurityMiddleware
```

2. Check static files settings:
```python
STATIC_URL = '/static/'
STATIC_ROOT = os.path.join(BASE_DIR, 'staticfiles')
STATICFILES_STORAGE = 'whitenoise.storage.CompressedManifestStaticFilesStorage'
```

3. Collect static files manually:
```bash
cd backend && python manage.py collectstatic --noinput --clear
```

### Collectstatic Fails

**Symptoms:**
- Build fails during collectstatic
- Missing static files
- Permission errors

**Solutions:**
```bash
# Check for missing directories
mkdir -p backend/staticfiles
mkdir -p backend/media

# Run with verbose output
cd backend && python manage.py collectstatic --noinput -v 2
```

## 🌐 Network & Connectivity Issues

### WebSocket Connection Fails

**Symptoms:**
- Real-time features not working
- Messaging system fails
- WebSocket errors in browser console

**Solutions:**
1. Check ASGI configuration:
```python
# In settings.py
ASGI_APPLICATION = 'servicesbladi.asgi.application'
```

2. Verify Railway supports WebSockets:
- Railway supports WebSockets by default
- Check if using correct protocol (`wss://` for HTTPS)

### External API Failures

**Symptoms:**
- Gemini API calls fail
- Email sending fails
- Third-party service errors

**Solutions:**
1. Check environment variables are set
2. Verify API keys are valid
3. Check Railway's outbound network policies

## 📊 Performance Issues

### Slow Response Times

**Symptoms:**
- Pages load slowly
- Database queries timeout
- High resource usage

**Solutions:**
1. Check database query efficiency:
```bash
# Enable Django debug toolbar (development only)
# Or use Django's database logging
```

2. Optimize static files:
```python
# Use compressed static files
STATICFILES_STORAGE = 'whitenoise.storage.CompressedManifestStaticFilesStorage'
```

3. Monitor Railway metrics in dashboard

### Memory Issues

**Symptoms:**
- Application crashes
- Out of memory errors
- Slow performance

**Solutions:**
1. Optimize Docker image:
```dockerfile
# Use multi-stage build
# Remove unnecessary packages after install
```

2. Reduce worker processes if needed:
```
# In Procfile
web: cd backend && gunicorn servicesbladi.wsgi:application --bind 0.0.0.0:$PORT --workers 2 --timeout 120
```

## 🔄 Deployment Process Issues

### Release Phase Failures

**Symptoms:**
- Migrations don't run
- Static files not collected
- Release phase times out

**Solutions:**
1. Check Procfile release command:
```
release: cd backend && python manage.py migrate && python manage.py createcachetable --noinput && python manage.py collectstatic --noinput
```

2. Run commands manually if release fails:
```bash
# In Railway terminal
cd backend && python manage.py migrate
cd backend && python manage.py collectstatic --noinput
```

### Rollback Procedures

**If deployment fails completely:**

1. **Quick Fix - Revert Changes:**
```bash
git revert HEAD
git push origin main
# Railway will auto-deploy previous version
```

2. **Manual Rollback in Railway:**
- Go to Railway dashboard → Deployments
- Click on previous successful deployment
- Click "Redeploy"

3. **Database Rollback (if needed):**
```bash
# Connect to Railway database
cd backend && python manage.py migrate app_name migration_number
```

## 📞 Getting Help

### Railway Support Channels
- Railway Discord: [discord.gg/railway](https://discord.gg/railway)
- Railway Documentation: [docs.railway.app](https://docs.railway.app)
- Railway Status: [status.railway.app](https://status.railway.app)

### Django Resources
- Django Documentation: [docs.djangoproject.com](https://docs.djangoproject.com)
- Django Forum: [forum.djangoproject.com](https://forum.djangoproject.com)

### Emergency Contacts
- Railway Support (for critical issues)
- Your development team
- Database administrator (if applicable)

---

## 🎯 Prevention Checklist

**Before Each Deployment:**
- [ ] Test locally with production settings
- [ ] Run `python manage.py check --deploy`
- [ ] Verify all environment variables are set
- [ ] Test database migrations on staging
- [ ] Check static files collection works
- [ ] Verify all dependencies are in requirements.txt
- [ ] Test with DEBUG=False locally

**After Each Deployment:**
- [ ] Monitor Railway logs for 5-10 minutes
- [ ] Test critical user flows
- [ ] Verify static files load correctly
- [ ] Check database connections
- [ ] Test admin panel access
- [ ] Monitor application performance

This troubleshooting matrix covers 95% of common Railway deployment issues. Keep this handy during your deployment process!
