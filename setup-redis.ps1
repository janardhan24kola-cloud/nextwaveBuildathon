# PowerShell script to add Redis configuration to .env file

$envPath = "backend\.env"

if (Test-Path $envPath) {
    $content = Get-Content $envPath -Raw
    
    # Check if Redis config already exists
    if ($content -notmatch "REDIS_HOST") {
        $redisConfig = @"

# Redis Configuration (for Email Queue)
# Option 1: For local Redis (if running locally)
# REDIS_HOST=localhost
# REDIS_PORT=6379
# REDIS_PASSWORD=

# Option 2: For Upstash Redis (recommended - free tier available)
# Get free Redis at: https://upstash.com/
# REDIS_HOST=your-redis-host.upstash.io
# REDIS_PORT=6379
# REDIS_PASSWORD=your-redis-password

# Option 3: For Redis Cloud (free tier available)
# Get free Redis at: https://redis.com/try-free/
# REDIS_HOST=your-redis-host.redis.cloud
# REDIS_PORT=12345
# REDIS_PASSWORD=your-redis-password

# Uncomment the Redis configuration above to enable email queue
"@
        
        Add-Content -Path $envPath -Value $redisConfig
        Write-Host "✅ Redis configuration template added to .env file" -ForegroundColor Green
        Write-Host ""
        Write-Host "📝 Next steps:" -ForegroundColor Yellow
        Write-Host "1. Open backend\.env in a text editor"
        Write-Host "2. Uncomment and fill in your Redis credentials"
        Write-Host "3. Restart your server"
    } else {
        Write-Host "ℹ️  Redis configuration already exists in .env file" -ForegroundColor Cyan
    }
} else {
    Write-Host "❌ .env file not found at $envPath" -ForegroundColor Red
}

