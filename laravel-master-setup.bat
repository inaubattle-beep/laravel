@echo off
setlocal enabledelayedexpansion

:: =========================================================================
:: Name:     Laravel Master CI/CD & Setup Script (Windows/Batch)
:: Purpose:  Complete Laravel development workflow for Windows environments.
:: Author:   Antigravity
:: =========================================================================

:: --- CONFIGURATION DEFAULTS ---
set "INSTALL_TEMPLATE=yes"
set "INSTALL_PLUGINS=yes"
set "INSTALL_DEBUGGER=yes"
set "INSTALL_DEVTOOLS=yes"
set "BUILD_ASSETS=yes"
set "RUN_MIGRATIONS=yes"

:: --- COLORS (Simple approach for CMD) ---
set "RESET="
set "BOLD="
set "RED=[ERROR]"
set "GREEN=[OK]"
set "YELLOW=[!]"
set "BLUE=[*]"
set "CYAN=[*]"

:MAIN_MENU
cls
echo ====================================================
echo    LARAVEL BATCH MASTER (Windows Edition)
echo ====================================================
echo.
echo   [1]  New Project Setup     - Fresh Laravel install
echo   [2]  Quick Build           - Install deps ^& build assets
echo   [3]  Server Deploy         - Remote SSH deployment
echo   [4]  System Check          - Verify prerequisites
echo   [5]  Toggle Options        - Customize install settings
echo   [0]  Exit
echo.
echo Current Settings:
echo   Template: %INSTALL_TEMPLATE% | Plugins: %INSTALL_PLUGINS% | Debug: %INSTALL_DEBUGGER%
echo   DevTools: %INSTALL_DEVTOOLS% | Assets: %BUILD_ASSETS%   | Migrate: %RUN_MIGRATIONS%
echo.

set /p choice="Select option [0-5]: "
if "%choice%"=="1" goto NEW_PROJECT
if "%choice%"=="2" goto QUICK_BUILD
if "%choice%"=="3" goto SERVER_DEPLOY
if "%choice%"=="4" call :CHECK_PREREQUISITES & pause & goto MAIN_MENU
if "%choice%"=="5" goto TOGGLE_OPTIONS
if "%choice%"=="0" exit /b 0
goto MAIN_MENU

:CHECK_PREREQUISITES
echo %CYAN% Checking system prerequisites...
set "PREREQ_OK=0"
for %%c in (php composer git node npm) do (
    where %%c >nul 2>nul
    if !errorlevel! neq 0 (
        echo %RED% %%c is not installed.
        set "PREREQ_OK=1"
    ) else (
        echo %GREEN% %%c found.
    )
)
exit /b %PREREQ_OK%

:NEW_PROJECT
cls
echo ====================================================
echo            NEW LARAVEL PROJECT SETUP
echo ====================================================
echo.

call :CHECK_PREREQUISITES
if %errorlevel% neq 0 (
    echo %RED% Prerequisites check failed.
    pause
    goto MAIN_MENU
)

set /p project_name="Enter project name [laravel-app]: "
if "%project_name%"=="" set "project_name=laravel-app"

if exist "%project_name%" (
    echo %RED% Directory '%project_name%' already exists.
    pause
    goto MAIN_MENU
)

echo.
echo Select Authentication Template:
echo   [1] Standard Laravel (Blade)
echo   [2] Laravel Breeze (Blade + Alpine)
echo   [3] Laravel Breeze (Vue + SSR)
echo   [4] Laravel Breeze (React + SSR)
echo   [5] Laravel Jetstream (Inertia)
echo   [6] API Only (Sanctum)
echo   [7] None (Manual)
set /p template_choice="Enter choice [2]: "
if "%template_choice%"=="" set "template_choice=2"

echo.
echo Select Database:
echo   [1] SQLite (Development)
echo   [2] MySQL
echo   [3] PostgreSQL
set /p db_choice="Enter choice [1]: "
if "%db_choice%"=="" set "db_choice=1"

echo %CYAN% Creating Laravel project: %project_name%
call composer create-project --prefer-dist laravel/laravel "%project_name%"

cd "%project_name%" || goto MAIN_MENU

echo %CYAN% Initializing Git...
call git init -b main --quiet
call git add .
call git commit -m "chore: initial laravel installation" --quiet

:: --- Database Setup ---
if "%db_choice%"=="1" (
    echo %CYAN% Setting up SQLite...
    copy /y NUL database\database.sqlite >nul
    powershell -Command "(gc .env) -replace '^DB_CONNECTION=.*', 'DB_CONNECTION=sqlite' | Out-File -encoding ASCII .env"
    powershell -Command "(gc .env) -replace '^DB_DATABASE=.*', 'DB_DATABASE=%cd%\database\database.sqlite' | Out-File -encoding ASCII .env"
    echo /database/database.sqlite >> .gitignore
    echo %GREEN% SQLite configured.
)
if "%db_choice%"=="2" (
    echo %CYAN% Configuring MySQL...
    set /p db_name="    Database name [laravel]: "
    if "!db_name!"=="" set "db_name=laravel"
    set /p db_user="    Database user [root]: "
    if "!db_user!"=="" set "db_user=root"
    set /p db_pass="    Database password []: "
    powershell -Command "(gc .env) -replace '^DB_DATABASE=.*', 'DB_DATABASE=!db_name!' | Out-File -encoding ASCII .env"
    powershell -Command "(gc .env) -replace '^DB_USERNAME=.*', 'DB_USERNAME=!db_user!' | Out-File -encoding ASCII .env"
    powershell -Command "(gc .env) -replace '^DB_PASSWORD=.*', 'DB_PASSWORD=!db_pass!' | Out-File -encoding ASCII .env"
    echo %GREEN% MySQL configured.
)
if "%db_choice%"=="3" (
    echo %CYAN% Configuring PostgreSQL...
    set /p db_name="    Database name [laravel]: "
    if "!db_name!"=="" set "db_name=laravel"
    set /p db_user="    Database user [postgres]: "
    if "!db_user!"=="" set "db_user=postgres"
    set /p db_pass="    Database password []: "
    powershell -Command "(gc .env) -replace '^DB_CONNECTION=.*', 'DB_CONNECTION=pgsql' | Out-File -encoding ASCII .env"
    powershell -Command "(gc .env) -replace '^DB_DATABASE=.*', 'DB_DATABASE=!db_name!' | Out-File -encoding ASCII .env"
    powershell -Command "(gc .env) -replace '^DB_USERNAME=.*', 'DB_USERNAME=!db_user!' | Out-File -encoding ASCII .env"
    powershell -Command "(gc .env) -replace '^DB_PASSWORD=.*', 'DB_PASSWORD=!db_pass!' | Out-File -encoding ASCII .env"
    echo %GREEN% PostgreSQL configured.
)
call git add .env .gitignore
call git commit -m "config: database setup" --quiet

if "%template_choice%"=="1" (
    echo %CYAN% Skipping template (Standard Blade).
)
if "%template_choice%"=="2" (
    echo %CYAN% Installing Breeze (Blade + Alpine)...
    call composer require laravel/breeze --dev --quiet
    call php artisan breeze:install blade --quiet
)
if "%template_choice%"=="3" (
    echo %CYAN% Installing Breeze (Vue + SSR)...
    call composer require laravel/breeze --dev --quiet
    call php artisan breeze:install vue --ssr --quiet
)
if "%template_choice%"=="4" (
    echo %CYAN% Installing Breeze (React + SSR)...
    call composer require laravel/breeze --dev --quiet
    call php artisan breeze:install react --ssr --quiet
)
if "%template_choice%"=="5" (
    echo %CYAN% Installing Jetstream (Inertia)...
    call composer require laravel/jetstream --dev --quiet
    call php artisan jetstream:install inertia --quiet
)
if "%template_choice%"=="6" (
    echo %CYAN% Installing API (Sanctum)...
    call php artisan install:api
)
if not "%template_choice%"=="1" (
    if not "%template_choice%"=="7" (
        call git add .
        call git commit -m "feat: install authentication template" --quiet
        echo %GREEN% Template installed.
    )
)

:: --- Admin Panel Setup ---
echo.
echo Select Admin Panel:
echo   [1] Filament (Modern, Recommended)
echo   [2] Voyager (Zero-config)
echo   [3] None (Manual)
set /p admin_choice="Enter choice [1]: "
if "%admin_choice%"=="" set "admin_choice=1"

if "%admin_choice%"=="1" (
    echo %CYAN% Installing Filament Admin Panel...
    call composer require filament/filament --quiet
    call php artisan filament:install --panels=admin --force --quiet
    echo %CYAN% Generating default admin user resource...
    call php artisan make:filament-resource User --generate --force --quiet
    call git add .
    call git commit -m "feat: install filament admin panel with user resource" --quiet
    echo %GREEN% Filament admin panel installed at /admin
)
if "%admin_choice%"=="2" (
    echo %CYAN% Installing Voyager Admin Panel...
    call composer require tcg/voyager --quiet
    call php artisan voyager:install --with-dummy-data --force --quiet
    call git add .
    call git commit -m "feat: install voyager admin panel" --quiet
    echo %GREEN% Voyager admin panel installed at /admin
)
if "%admin_choice%"=="3" (
    echo %CYAN% Skipping admin panel installation.
)

:: --- Plugins & Tools ---
if "%INSTALL_PLUGINS%"=="yes" (
    echo %CYAN% Installing Spatie (Permission, ActivityLog)...
    call composer require spatie/laravel-permission spatie/laravel-activitylog --quiet
    call php artisan vendor:publish --provider="Spatie\Permission\PermissionServiceProvider" --force
    call php artisan vendor:publish --provider="Spatie\Activitylog\ActivitylogServiceProvider" --tag="migrations" --force
    call git add .
    call git commit -m "feat: install spatie plugins" --quiet
)

if "%INSTALL_DEBUGGER%"=="yes" (
    echo %CYAN% Installing Telescope ^& Debugbar...
    call composer require laravel/telescope barryvdh/laravel-debugbar --dev --quiet
    call php artisan telescope:install --force
    call git add .
    call git commit -m "chore: install debugger tools" --quiet
)

if "%INSTALL_DEVTOOLS%"=="yes" (
    echo %CYAN% Installing IDE Helper ^& Query Detector...
    call composer require barryvdh/laravel-ide-helper beyondcode/laravel-query-detector crestapps/laravel-code-generator --dev --quiet
    call php artisan ide-helper:generate --quiet
    call php artisan ide-helper:meta --quiet
    call php artisan vendor:publish --provider="BeyondCode\QueryDetector\QueryDetectorServiceProvider" --force
    call git add .
    call git commit -m "chore: install dev tools" --quiet
)

if "%BUILD_ASSETS%"=="yes" (
    echo %CYAN% Building frontend assets...
    call npm install --quiet
    call npm run build --quiet
    call git add .
    call git commit -m "build: compile assets" --quiet
)

if "%RUN_MIGRATIONS%"=="yes" (
    echo %CYAN% Running migrations...
    call php artisan migrate --force
)

cls
echo ====================================================
echo            PROJECT SETUP COMPLETE!
echo ====================================================
echo.
echo Project:   %project_name%
echo Location:  %cd%
echo.
echo Quick Commands:
echo   cd %project_name%
echo   php artisan serve
pause
cd ..
goto MAIN_MENU

:QUICK_BUILD
cls
echo %CYAN% Quick Build starting...
set /p project_path="Enter project path [.]: "
if "%project_path%"=="" set "project_path=."
pushd "%project_path%" || goto MAIN_MENU

echo %CYAN% Installing dependencies...
call composer install --prefer-dist --no-interaction
call npm install
call npm run build

if "%RUN_MIGRATIONS%"=="yes" (
    call php artisan migrate --force
)

call php artisan optimize
echo %GREEN% Quick build complete!
pause
popd
goto MAIN_MENU

:SERVER_DEPLOY
cls
echo ====================================================
echo                   SERVER DEPLOYMENT
echo ====================================================
set /p server_user="Server username [root]: "
if "!server_user!"=="" set "server_user=root"
set /p server_ip="Server IP address: "
set /p server_path="Remote path [/var/www/html]: "
if "!server_path!"=="" set "server_path=/var/www/html"
set /p git_branch="Git branch [main]: "
if "!git_branch!"=="" set "git_branch=main"

echo %CYAN% Committing and pushing changes...
call git add .
set /p commit_msg="Commit message [Auto-deploy]: "
if "!commit_msg!"=="" set "commit_msg=Auto-deploy"
call git commit -m "!commit_msg!"
call git push origin "%git_branch%"

echo %CYAN% Running remote deployment script...
ssh %server_user%@%server_ip% "cd \"%server_path%\" && git pull origin \"%git_branch%\" && composer install --no-dev --optimize-autoloader && php artisan migrate --force && php artisan config:cache && php artisan route:cache && php artisan view:cache && npm install && npm run build"

echo %GREEN% Server deployment complete!
pause
goto MAIN_MENU

:TOGGLE_OPTIONS
cls
echo Configure Installation Options:
echo.
echo   [1] Install Template:  %INSTALL_TEMPLATE%
echo   [2] Install Plugins:   %INSTALL_PLUGINS%
echo   [3] Install Debugger:  %INSTALL_DEBUGGER%
echo   [4] Install DevTools:  %INSTALL_DEVTOOLS%
echo   [5] Build Assets:      %BUILD_ASSETS%
echo   [6] Run Migrations:    %RUN_MIGRATIONS%
echo   [0] Back to Menu
echo.
set /p opt="Choice: "
if "%opt%"=="1" (if "%INSTALL_TEMPLATE%"=="yes" (set "INSTALL_TEMPLATE=no") else (set "INSTALL_TEMPLATE=yes"))
if "%opt%"=="2" (if "%INSTALL_PLUGINS%"=="yes" (set "INSTALL_PLUGINS=no") else (set "INSTALL_PLUGINS=yes"))
if "%opt%"=="3" (if "%INSTALL_DEBUGGER%"=="yes" (set "INSTALL_DEBUGGER=no") else (set "INSTALL_DEBUGGER=yes"))
if "%opt%"=="4" (if "%INSTALL_DEVTOOLS%"=="yes" (set "INSTALL_DEVTOOLS=no") else (set "INSTALL_DEVTOOLS=yes"))
if "%opt%"=="5" (if "%BUILD_ASSETS%"=="yes" (set "BUILD_ASSETS=no") else (set "BUILD_ASSETS=yes"))
if "%opt%"=="6" (if "%RUN_MIGRATIONS%"=="yes" (set "RUN_MIGRATIONS=no") else (set "RUN_MIGRATIONS=yes"))
if "%opt%"=="0" goto MAIN_MENU
goto TOGGLE_OPTIONS
