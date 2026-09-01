# =========================================================================
# Name:     Laravel Master CI/CD & Setup Script (Windows/PowerShell)
# Purpose:  Complete Laravel development workflow for Windows environments.
# Author:   Antigravity
# =========================================================================

# --- CONFIGURATION DEFAULTS ---
$Global:InstallTemplate = "yes"
$Global:InstallPlugins = "yes"
$Global:InstallDebugger = "yes"
$Global:InstallDevTools = "yes"
$Global:BuildAssets = "yes"
$Global:RunMigrations = "yes"

# --- HELPER FUNCTIONS ---

function Write-Info($msg) { Write-Host "[*] $msg" -ForegroundColor Cyan }
function Write-Success($msg) { Write-Host "[OK] $msg" -ForegroundColor Green }
function Write-Warn($msg) { Write-Host "[!] $msg" -ForegroundColor Yellow }
function Write-Error($msg) { Write-Host "[ERROR] $msg" -ForegroundColor Red }

function Check-Prerequisites {
    Write-Info "Checking system prerequisites..."
    $ok = $true
    $cmds = @("php", "composer", "git", "node", "npm")
    
    foreach ($cmd in $cmds) {
        if (Get-Command $cmd -ErrorAction SilentlyContinue) {
            Write-Success "$cmd found: $((& $cmd --version)[0])"
        } else {
            Write-Error "$cmd is not installed."
            $ok = $false
        }
    }
    return $ok
}

function Configure-Database {
    param ($choice)
    
    switch ($choice) {
        "1" {
            Write-Info "Setting up SQLite..."
            $dbPath = New-Item -Path "database\database.sqlite" -ItemType File -Force
            $env = Get-Content .env
            $env = $env -replace '^DB_CONNECTION=.*', 'DB_CONNECTION=sqlite'
            $env = $env -replace '^DB_DATABASE=.*', "DB_DATABASE=$($dbPath.FullName)"
            $env | Set-Content .env -Encoding ASCII
            Add-Content .gitignore "`n/database/database.sqlite"
            Write-Success "SQLite configured."
        }
        "2" {
            Write-Info "Configuring MySQL..."
            $dbName = Read-Host "    Database name [laravel]"
            if (-not $dbName) { $dbName = "laravel" }
            $dbUser = Read-Host "    Database user [root]"
            if (-not $dbUser) { $dbUser = "root" }
            $dbPass = Read-Host "    Database password []"
            
            $env = Get-Content .env
            $env = $env -replace '^DB_DATABASE=.*', "DB_DATABASE=$dbName"
            $env = $env -replace '^DB_USERNAME=.*', "DB_USERNAME=$dbUser"
            $env = $env -replace '^DB_PASSWORD=.*', "DB_PASSWORD=$dbPass"
            $env | Set-Content .env -Encoding ASCII
            Write-Success "MySQL configured."
        }
        "3" {
            Write-Info "Configuring PostgreSQL..."
            $dbName = Read-Host "    Database name [laravel]"
            if (-not $dbName) { $dbName = "laravel" }
            $dbUser = Read-Host "    Database user [postgres]"
            if (-not $dbUser) { $dbUser = "postgres" }
            $dbPass = Read-Host "    Database password []"
            
            $env = Get-Content .env
            $env = $env -replace '^DB_CONNECTION=.*', 'DB_CONNECTION=pgsql'
            $env = $env -replace '^DB_DATABASE=.*', "DB_DATABASE=$dbName"
            $env = $env -replace '^DB_USERNAME=.*', "DB_USERNAME=$dbUser"
            $env = $env -replace '^DB_PASSWORD=.*', "DB_PASSWORD=$dbPass"
            $env | Set-Content .env -Encoding ASCII
            Write-Success "PostgreSQL configured."
        }
    }
    git add .env .gitignore
    git commit -m "config: database setup" --quiet
}

function Install-Template {
    param ($choice)
    
    switch ($choice) {
        "1" { Write-Info "Skipping template (Standard Blade)." }
        "2" {
            Write-Info "Installing Breeze (Blade + Alpine)..."
            composer require laravel/breeze --dev --quiet
            php artisan breeze:install blade --quiet
        }
        "3" {
            Write-Info "Installing Breeze (Vue + SSR)..."
            composer require laravel/breeze --dev --quiet
            php artisan breeze:install vue --ssr --quiet
        }
        "4" {
            Write-Info "Installing Breeze (React + SSR)..."
            composer require laravel/breeze --dev --quiet
            php artisan breeze:install react --ssr --quiet
        }
        "5" {
            Write-Info "Installing Jetstream (Inertia)..."
            composer require laravel/jetstream --dev --quiet
            php artisan jetstream:install inertia --quiet
        }
        "6" {
            Write-Info "Installing API (Sanctum)..."
            php artisan install:api
        }
    }
    
    if ($choice -ne "1" -and $choice -ne "7") {
        git add .
        git commit -m "feat: install authentication template" --quiet
        Write-Success "Template installed."
    }
}

function Install-AdminPanel {
    param ($choice)
    
    switch ($choice) {
        "1" {
            Write-Info "Installing Filament Admin Panel..."
            composer require filament/filament --quiet
            php artisan filament:install --panels=admin --force --quiet
            Write-Info "Generating default admin user resource..."
            php artisan make:filament-resource User --generate --force --quiet
            git add .
            git commit -m "feat: install filament admin panel with user resource" --quiet
            Write-Success "Filament admin panel installed at /admin"
        }
        "2" {
            Write-Info "Installing Voyager Admin Panel..."
            composer require tcg/voyager --quiet
            php artisan voyager:install --with-dummy-data --force --quiet
            Write-Success "Voyager admin panel installed at /admin"
            git add .
            git commit -m "feat: install voyager admin panel" --quiet
        }
        "3" { Write-Info "Skipping admin panel installation." }
    }
}

# --- MAIN WORKFLOWS ---

function New-Project {
    Clear-Host
    Write-Host "====================================================" -ForegroundColor Blue -Object ""
    Write-Host "           NEW LARAVEL PROJECT SETUP                 " -ForegroundColor Blue -Object ""
    Write-Host "====================================================" -ForegroundColor Blue -Object ""
    Write-Host ""
    
    if (-not (Check-Prerequisites)) {
        Write-Error "Prerequisites check failed."
        Read-Host "Press enter to return to menu..."
        return
    }
    
    $projectName = Read-Host "Enter project name [laravel-app]"
    if (-not $projectName) { $projectName = "laravel-app" }
    
    if (Test-Path $projectName) {
        Write-Error "Directory '$projectName' already exists."
        Read-Host "Press enter to return to menu..."
        return
    }
    
    Write-Host "`nSelect Authentication Template:"
    Write-Host "  [1] Standard Laravel (Blade)"
    Write-Host "  [2] Laravel Breeze (Blade + Alpine)"
    Write-Host "  [3] Laravel Breeze (Vue + SSR)"
    Write-Host "  [4] Laravel Breeze (React + SSR)"
    Write-Host "  [5] Laravel Jetstream (Inertia)"
    Write-Host "  [6] API Only (Sanctum)"
    Write-Host "  [7] None (Manual)"
    $templateChoice = Read-Host "Enter choice [2]"
    if (-not $templateChoice) { $templateChoice = "2" }
    
    Write-Host "`nSelect Database:"
    Write-Host "  [1] SQLite (Development)"
    Write-Host "  [2] MySQL"
    Write-Host "  [3] PostgreSQL"
    $dbChoice = Read-Host "Enter choice [1]"
    if (-not $dbChoice) { $dbChoice = "1" }
    
    Write-Info "Creating Laravel project: $projectName"
    composer create-project --prefer-dist laravel/laravel "$projectName"
    
    Set-Location $projectName
    
    Write-Info "Initializing Git..."
    git init -b main --quiet
    git add .
    git commit -m "chore: initial laravel installation" --quiet
    
    Configure-Database $dbChoice
    Install-Template $templateChoice
    
    Write-Host "`nSelect Admin Panel:"
    Write-Host "  [1] Filament (Modern, Recommended)"
    Write-Host "  [2] Voyager (Zero-config)"
    Write-Host "  [3] None (Manual)"
    $adminChoice = Read-Host "Enter choice [1]"
    if (-not $adminChoice) { $adminChoice = "1" }
    
    Install-AdminPanel $adminChoice
    
    if ($Global:InstallPlugins -eq "yes") {
        Write-Info "Installing Spatie (Permission, ActivityLog)..."
        composer require spatie/laravel-permission spatie/laravel-activitylog --quiet
        php artisan vendor:publish --provider="Spatie\Permission\PermissionServiceProvider" --force
        php artisan vendor:publish --provider="Spatie\Activitylog\ActivitylogServiceProvider" --tag="migrations" --force
        git add .
        git commit -m "feat: install spatie plugins" --quiet
    }
    
    if ($Global:InstallDebugger -eq "yes") {
        Write-Info "Installing Telescope & Debugbar..."
        composer require laravel/telescope barryvdh/laravel-debugbar --dev --quiet
        php artisan telescope:install --force
        git add .
        git commit -m "chore: install debugger tools" --quiet
    }
    
    if ($Global:InstallDevTools -eq "yes") {
        Write-Info "Installing IDE Helper & Query Detector..."
        composer require barryvdh/laravel-ide-helper beyondcode/laravel-query-detector crestapps/laravel-code-generator --dev --quiet
        php artisan ide-helper:generate --quiet
        php artisan ide-helper:meta --quiet
        php artisan vendor:publish --provider="BeyondCode\QueryDetector\QueryDetectorServiceProvider" --force
        git add .
        git commit -m "chore: install dev tools" --quiet
    }
    
    if ($Global:BuildAssets -eq "yes") {
        Write-Info "Building frontend assets..."
        npm install --quiet
        npm run build --quiet
        git add .
        git commit -m "build: compile assets" --quiet
    }
    
    if ($Global:RunMigrations -eq "yes") {
        Write-Info "Running migrations..."
        php artisan migrate --force
    }
    
    Clear-Host
    Write-Host "====================================================" -ForegroundColor Green
    Write-Host "           PROJECT SETUP COMPLETE!                   " -ForegroundColor Green
    Write-Host "====================================================" -ForegroundColor Green
    Write-Host "`nProject:   $projectName"
    Write-Host "Location:  $((Get-Location).Path)"
    Write-Host "`nQuick Commands:"
    Write-Host "  cd $projectName"
    Write-Host "  php artisan serve"
    Read-Host "Press enter to return to menu..."
    Set-Location ..
}

function Quick-Build {
    Clear-Host
    Write-Info "Quick Build starting..."
    $projectPath = Read-Host "Enter project path [.]"
    if (-not $projectPath) { $projectPath = "." }
    
    Push-Location $projectPath
    
    Write-Info "Installing dependencies..."
    composer install --prefer-dist --no-interaction
    npm install
    npm run build
    
    if ($Global:RunMigrations -eq "yes") {
        php artisan migrate --force
    }
    
    php artisan optimize
    Write-Success "Quick build complete!"
    Read-Host "Press enter to return..."
    Pop-Location
}

function Server-Deploy {
    Clear-Host
    Write-Host "====================================================" -ForegroundColor Blue
    Write-Host "                  SERVER DEPLOYMENT                  " -ForegroundColor Blue
    Write-Host "====================================================" -ForegroundColor Blue
    
    $serverUser = Read-Host "Server username [root]"
    if (-not $serverUser) { $serverUser = "root" }
    $serverIp = Read-Host "Server IP address"
    $serverPath = Read-Host "Remote path [/var/www/html]"
    if (-not $serverPath) { $serverPath = "/var/www/html" }
    $gitBranch = Read-Host "Git branch [main]"
    if (-not $gitBranch) { $gitBranch = "main" }
    
    Write-Info "Committing and pushing changes..."
    git add .
    $commitMsg = Read-Host "Commit message [Auto-deploy]"
    if (-not $commitMsg) { $commitMsg = "Auto-deploy" }
    git commit -m "$commitMsg"
    git push origin "$gitBranch"
    
    $deployCommand = "cd `"$serverPath`" && git pull origin `"$gitBranch`" && composer install --no-dev --optimize-autoloader && php artisan migrate --force && php artisan config:cache && php artisan route:cache && php artisan view:cache && npm install && npm run build"
    
    ssh "$serverUser@$serverIp" $deployCommand
    
    Write-Success "Server deployment complete!"
    Read-Host "Press enter to return..."
}

function Show-Menu {
    Clear-Host
    Write-Host "====================================================" -ForegroundColor Cyan
    Write-Host "   LARAVEL POWERSHELL MASTER (Windows Edition)       " -ForegroundColor Cyan
    Write-Host "====================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  [1]  New Project Setup     - Fresh Laravel install"
    Write-Host "  [2]  Quick Build           - Install deps & build assets"
    Write-Host "  [3]  Server Deploy         - Remote SSH deployment"
    Write-Host "  [4]  System Check          - Verify prerequisites"
    Write-Host "  [5]  Toggle Options        - Customize install settings"
    Write-Host "  [0]  Exit"
    Write-Host ""
    Write-Host "Current Settings:"
    Write-Host "  Template: $($Global:InstallTemplate) | Plugins: $($Global:InstallPlugins) | Debug: $($Global:InstallDebugger)" -ForegroundColor Yellow
    Write-Host "  DevTools: $($Global:InstallDevTools) | Assets: $($Global:BuildAssets) | Migrate: $($Global:RunMigrations)" -ForegroundColor Yellow
    Write-Host ""
    $choice = Read-Host "Select option [0-5]"
    return $choice
}

function Toggle-Options {
    while ($true) {
        Clear-Host
        Write-Host "Configure Installation Options:`n" -ForegroundColor Bold
        Write-Host "  [1] Install Template:  $Global:InstallTemplate"
        Write-Host "  [2] Install Plugins:   $Global:InstallPlugins"
        Write-Host "  [3] Install Debugger:  $Global:InstallDebugger"
        Write-Host "  [4] Install DevTools:  $Global:InstallDevTools"
        Write-Host "  [5] Build Assets:      $Global:BuildAssets"
        Write-Host "  [6] Run Migrations:    $Global:RunMigrations"
        Write-Host "  [0] Back to Menu"
        $opt = Read-Host "Choice"
        
        switch ($opt) {
            "1" { $Global:InstallTemplate = if ($Global:InstallTemplate -eq "yes") { "no" } else { "yes" } }
            "2" { $Global:InstallPlugins = if ($Global:InstallPlugins -eq "yes") { "no" } else { "yes" } }
            "3" { $Global:InstallDebugger = if ($Global:InstallDebugger -eq "yes") { "no" } else { "yes" } }
            "4" { $Global:InstallDevTools = if ($Global:InstallDevTools -eq "yes") { "no" } else { "yes" } }
            "5" { $Global:BuildAssets = if ($Global:BuildAssets -eq "yes") { "no" } else { "yes" } }
            "6" { $Global:RunMigrations = if ($Global:RunMigrations -eq "yes") { "no" } else { "yes" } }
            "0" { return }
        }
    }
}

# --- PRIMARY LOOP ---

while ($true) {
    $choice = Show-Menu
    switch ($choice) {
        "1" { New-Project }
        "2" { Quick-Build }
        "3" { Server-Deploy }
        "4" { Check-Prerequisites; Read-Host "Press enter..." }
        "5" { Toggle-Options }
        "0" { exit }
        Default { Write-Warn "Invalid option."; Start-Sleep -Seconds 1 }
    }
}
