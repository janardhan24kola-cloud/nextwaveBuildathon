# Script to add GEMINI_API_KEY to .env file
# Run this script from the project root

Write-Host "=== Gemini API Key Setup ===" -ForegroundColor Cyan
Write-Host ""

$envPath = Join-Path $PSScriptRoot ".env"

# Check if .env exists
if (-not (Test-Path $envPath)) {
    Write-Host "❌ .env file not found!" -ForegroundColor Red
    Write-Host "Creating .env file..."
    New-Item -Path $envPath -ItemType File -Force | Out-Null
}

# Check if GEMINI_API_KEY already exists
$envContent = Get-Content $envPath -ErrorAction SilentlyContinue
$hasGeminiKey = $envContent | Select-String -Pattern "^GEMINI_API_KEY=" -Quiet

if ($hasGeminiKey) {
    Write-Host "⚠️  GEMINI_API_KEY already exists in .env file" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Current value:" -ForegroundColor Gray
    $envContent | Select-String -Pattern "^GEMINI_API_KEY=" | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
    Write-Host ""
    $update = Read-Host "Do you want to update it? (y/n)"
    if ($update -ne 'y' -and $update -ne 'Y') {
        Write-Host "Exiting without changes." -ForegroundColor Yellow
        exit 0
    }
    # Remove old entry
    $envContent = $envContent | Where-Object { $_ -notmatch "^GEMINI_API_KEY=" }
}

Write-Host ""
Write-Host "Please enter your Gemini API Key:" -ForegroundColor Cyan
Write-Host "  You can get one from: https://makersuite.google.com/app/apikey" -ForegroundColor Gray
Write-Host "  Or: https://aistudio.google.com/apikey" -ForegroundColor Gray
Write-Host "  Free tier available!" -ForegroundColor Gray
Write-Host ""
$apiKey = Read-Host "GEMINI_API_KEY"

if ([string]::IsNullOrWhiteSpace($apiKey)) {
    Write-Host "❌ API key cannot be empty!" -ForegroundColor Red
    exit 1
}

# Add the key to .env
$newLine = "GEMINI_API_KEY=$apiKey"
Add-Content -Path $envPath -Value $newLine -NoNewline

Write-Host ""
Write-Host "✅ GEMINI_API_KEY added to .env file!" -ForegroundColor Green
Write-Host ""
Write-Host "⚠️  IMPORTANT: Restart your backend server for changes to take effect!" -ForegroundColor Yellow
Write-Host "   Run: npm start (in the backend directory)" -ForegroundColor Gray
Write-Host ""

