# IceTime Deployment Guide

## Production Configuration

### Environment Variables

Set these environment variables in production:

```bash
# Database
DATABASE_URL=sqlite3:storage/production.sqlite3

# Rails
RAILS_ENV=production
SECRET_KEY_BASE=your_secret_key_base_here

# Action Cable (for real-time features)
CABLE_ADAPTER=redis
REDIS_URL=redis://localhost:6379/1

# Email (for password resets)
SMTP_ADDRESS=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your_email@gmail.com
SMTP_PASSWORD=your_app_password
```

### Generate Secret Key Base

```bash
bin/rails secret
```

### Database Setup

```bash
RAILS_ENV=production bin/rails db:create
RAILS_ENV=production bin/rails db:migrate
RAILS_ENV=production bin/rails db:seed
```

### Assets Precompilation

```bash
RAILS_ENV=production bin/rails assets:precompile
```

### Kamal Deployment (Recommended)

This app is configured for Kamal deployment. Update `config/deploy.yml`:

```yaml
service: icetime
image: your-registry/icetime
servers:
  web:
    - your-server-ip
registry:
  server: your-registry.com
  username: your-username
  password:
    - KAMAL_REGISTRY_PASSWORD
env:
  clear:
    SECRET_KEY_BASE: your_secret_key_base
    RAILS_ENV: production
```

Deploy with:

```bash
kamal setup
kamal deploy
```

### Manual Deployment

1. Copy files to server
2. Install dependencies: `bundle install --without development test`
3. Setup database: `RAILS_ENV=production bin/rails db:setup`
4. Precompile assets: `RAILS_ENV=production bin/rails assets:precompile`
5. Start server: `RAILS_ENV=production bin/rails server -p 3000`

### SSL/HTTPS

For production, ensure SSL is enabled. Update `config/environments/production.rb`:

```ruby
config.force_ssl = true
```

### Performance Optimizations

- Use Redis for Action Cable in production
- Enable gzip compression
- Use a CDN for assets
- Configure database connection pooling
- Set up monitoring (e.g., New Relic, Datadog)

### Backup Strategy

- Regular database backups
- Store backups off-site
- Test restore procedures

### Monitoring

- Set up error tracking (e.g., Sentry, Rollbar)
- Monitor application performance
- Set up uptime monitoring
- Log aggregation and analysis
