# 🚀 Railway Deployment Guide for ServicesBladi

## 📋 Prerequisites Checklist
- [ ] GitHub repository is up to date with all changes
- [ ] All files (Dockerfile, Procfile, requirements.txt, updated settings.py) are committed
- [ ] You have a Railway account (sign up at railway.app)

## 🎯 Step-by-Step Railway Deployment

### Step 1: Create Railway Project
1. Go to [railway.app](https://railway.app) and sign in with GitHub
2. Click "Start a New Project"
3. Select "Deploy from GitHub repo"
4. Choose your `servicesbladi_Hosting` repository
5. Railway will automatically detect the Dockerfile and start building

### Step 2: Add PostgreSQL Database
1. In your Railway project dashboard, click "Add Service"
2. Select "Database" → "PostgreSQL"
3. Railway will automatically create a PostgreSQL instance
4. The `DATABASE_URL` environment variable will be automatically set

### Step 3: Configure Environment Variables
1. Click on your web service (not the database)
2. Go to "Variables" tab
3. Add these environment variables:

```
DJANGO_SETTINGS_MODULE=servicesbladi.settings
SECRET_KEY=django-insecure-GENERATE-A-NEW-SECRET-KEY-HERE
DEBUG=False
EMAIL_HOST_USER=adval.devteam@gmail.com
EMAIL_HOST_PASSWORD=your-gmail-app-password
GEMINI_API_KEY=your-gemini-api-key
PORT=8000
PYTHONPATH=/app/backend
```

### Step 4: Generate a New Secret Key
Run this command locally to generate a secure secret key:
```bash
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
```
Copy the output and use it as your `SECRET_KEY` value.

### Step 5: Deploy and Run Migrations
1. Railway will automatically deploy after you set the environment variables
2. Once deployed, go to your service settings
3. In the "Settings" tab, make sure the "Start Command" is empty (we use Procfile)
4. The deployment will:
   - Run migrations via the release phase
   - Create cache table
   - Collect static files
   - Start Gunicorn web server

### Step 6: Run One-off Commands (if needed)
If you need to create a superuser or run additional commands:
1. In Railway dashboard, go to your web service
2. Click "Terminal" or use Railway CLI
3. Run commands like:
```bash
cd backend && python manage.py createsuperuser
cd backend && python manage.py collectstatic --noinput
```

## 🔍 Validation Checklist

### ✅ Basic Functionality
- [ ] Visit your Railway app URL (found in service dashboard)
- [ ] Homepage loads without errors
- [ ] Static files (CSS/JS/Images) load correctly
- [ ] Admin panel accessible at `/django-admin/`
- [ ] Can log in to admin panel

### ✅ Check Logs
1. Go to Railway dashboard → Your service → "Logs" tab
2. Look for:
   - [ ] `Gunicorn` server started successfully
   - [ ] No critical Django errors
   - [ ] Database connections working
   - [ ] Static files collected successfully

### ✅ Test Features
- [ ] User registration/login works
- [ ] Database operations work (create/read/update)
- [ ] File uploads work (if applicable)
- [ ] Chatbot functionality works
- [ ] WebSocket connections work (messaging)

## 🐛 Troubleshooting Common Issues

### Issue: DisallowedHost Error
**Solution:** Check that your Railway domain is in `ALLOWED_HOSTS` and `CSRF_TRUSTED_ORIGINS`
```python
# Should already be set in settings.py
ALLOWED_HOSTS = ['*.up.railway.app', '*.railway.app', ...]
CSRF_TRUSTED_ORIGINS = ['https://*.up.railway.app', ...]
```

### Issue: Static Files Not Loading (404 errors)
**Solutions:**
1. Check if collectstatic ran successfully in logs
2. Verify WhiteNoise is in MIDDLEWARE
3. Run manually: `cd backend && python manage.py collectstatic --noinput`

### Issue: Database Connection Errors
**Solutions:**
1. Verify PostgreSQL service is running in Railway
2. Check that `DATABASE_URL` environment variable is set
3. Ensure `psycopg2-binary` is in requirements.txt

### Issue: Build Failures
**Solutions:**
1. Check Dockerfile has all required system dependencies
2. Verify requirements.txt has all Python packages
3. Check Railway build logs for specific errors

### Issue: Migration Errors
**Solutions:**
1. Check if release phase completed successfully
2. Run migrations manually: `cd backend && python manage.py migrate`
3. If using custom fields, ensure all dependencies are installed

## 🎉 Post-Deployment Tasks

### 1. Create Superuser
```bash
cd backend && python manage.py createsuperuser
```

### 2. Configure Chatbot (if needed)
```bash
cd backend && python configure_chatbot.py
```

### 3. Set Up Custom Domain (Optional)
1. In Railway dashboard → Service → Settings
2. Add your custom domain
3. Configure DNS records as instructed

### 4. Set Up Media File Storage (Recommended)
For production, consider using cloud storage for media files:
- AWS S3
- Cloudinary
- Railway Volume (for persistent storage)

## 🔧 Railway CLI Commands (Optional)

Install Railway CLI for advanced management:
```bash
npm install -g @railway/cli
railway login
railway link [your-project-id]
railway run cd backend && python manage.py shell
```

## 📊 Monitoring and Logs

### Access Logs
- Railway Dashboard → Your Service → Logs tab
- Filter by error levels
- Set up log alerts if needed

### Performance Monitoring
- Monitor response times in Railway dashboard
- Set up uptime monitoring (recommended: UptimeRobot)
- Monitor database performance

## 🔄 Continuous Deployment

Railway automatically redeploys when you push to your main branch:
1. Make changes locally
2. Commit and push to GitHub
3. Railway automatically detects changes and redeploys
4. Monitor deployment in Railway dashboard

## 🆘 Support Resources

- Railway Documentation: [docs.railway.app](https://docs.railway.app)
- Railway Discord: Community support
- Django Documentation: [docs.djangoproject.com](https://docs.djangoproject.com)

---

**Your Railway app will be available at:** `https://[your-service-name].up.railway.app`

Check your Railway dashboard for the exact URL once deployment is complete!
