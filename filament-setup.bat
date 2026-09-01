@echo off
setlocal enabledelayedexpansion

:: =========================================================================
:: Name:     Filament Admin Panel Advanced Setup (Batch/Windows)
:: Purpose:  Enhanced Filament admin panel configuration with resources,
::           roles, permissions, and productivity features.
:: Author:   Antigravity
:: =========================================================================

:: --- CONFIGURATION ---
set "ADMIN_EMAIL=admin@example.com"
set "ADMIN_NAME=Administrator"
set "THEME=dark"
set "ENABLE_NOTIFICATIONS=yes"
set "ENABLE_ACTIVITY_LOG=yes"

:MAIN_MENU
cls
echo ====================================================
echo    FILAMENT ADVANCED SETUP (Windows Edition)
echo ====================================================
echo.
echo   [1]  Generate Admin Resources    - Create CRUD resources
echo   [2]  Configure Permissions       - Set up roles & abilities
echo   [3]  Enable Notifications        - Add browser notifications
echo   [4]  Setup API Documentation     - Generate Scribe docs
echo   [5]  Create Demo Dashboard       - Sample widgets
echo   [6]  Publish Assets              - Compile theme assets
echo   [7]  Configure Settings          - Theme, notifications, etc
echo   [0]  Exit
echo.

set /p choice="Choose an option: "

if "%choice%"=="1" goto GENERATE_RESOURCES
if "%choice%"=="2" goto CONFIGURE_PERMS
if "%choice%"=="3" goto ENABLE_NOTIFICATIONS
if "%choice%"=="4" goto SETUP_API_DOCS
if "%choice%"=="5" goto CREATE_DASHBOARD
if "%choice%"=="6" goto PUBLISH_ASSETS
if "%choice%"=="7" goto CONFIGURE_SETTINGS
if "%choice%"=="0" exit /b 0

goto MAIN_MENU

:GENERATE_RESOURCES
cls
echo [*] Admin Resource Generator
echo.
echo Select resources to generate:
echo   [1] User Management
echo   [2] Post/Article Management
echo   [3] Category Management
echo   [4] Tag Management
echo   [5] All (User, Post, Category, Tag)
echo   [6] Custom (Enter model name)
echo.

set /p res_choice="Enter choice: "

if "%res_choice%"=="1" (
    echo [*] Creating User Management resource...
    call php artisan make:filament-resource User --generate --force
    echo [OK] User resource generated!
)
if "%res_choice%"=="2" (
    echo [*] Creating Post Management resource...
    call php artisan make:filament-resource Post --generate --force
    echo [OK] Post resource generated!
)
if "%res_choice%"=="3" (
    echo [*] Creating Category Management resource...
    call php artisan make:filament-resource Category --generate --force
    echo [OK] Category resource generated!
)
if "%res_choice%"=="4" (
    echo [*] Creating Tag Management resource...
    call php artisan make:filament-resource Tag --generate --force
    echo [OK] Tag resource generated!
)
if "%res_choice%"=="5" (
    echo [*] Creating all resources...
    call php artisan make:filament-resource User --generate --force
    call php artisan make:filament-resource Post --generate --force
    call php artisan make:filament-resource Category --generate --force
    call php artisan make:filament-resource Tag --generate --force
    echo [OK] All resources generated!
)
if "%res_choice%"=="6" (
    set /p model_name="Enter model name (e.g., Product): "
    echo [*] Creating !model_name! resource...
    call php artisan make:filament-resource !model_name! --generate --force
    echo [OK] !model_name! resource generated!
)

call git add .
call git commit -m "feat: generate filament admin resources" --quiet

pause
goto MAIN_MENU

:CONFIGURE_PERMS
cls
echo [*] Permissions & Roles Configuration
echo.

echo [*] Installing Spatie Permission package...
call composer require spatie/laravel-permission --quiet

echo [*] Publishing migrations and config...
call php artisan vendor:publish --provider="Spatie\Permission\PermissionServiceProvider" --force --quiet

echo [*] Creating roles...
echo.
echo Run the following in 'php artisan tinker':
echo.
echo use Spatie\Permission\Models\Role;
echo Role::firstOrCreate(['name' =^> 'admin', 'guard_name' =^> 'web']);
echo Role::firstOrCreate(['name' =^> 'editor', 'guard_name' =^> 'web']);
echo Role::firstOrCreate(['name' =^> 'viewer', 'guard_name' =^> 'web']);
echo.
echo [OK] Permissions configured!
echo [!] Now run 'php artisan tinker' to assign permissions to roles.
echo.

call git add .
call git commit -m "feat: configure spatie permissions and roles" --quiet

pause
goto MAIN_MENU

:ENABLE_NOTIFICATIONS
cls
echo [*] Browser Notifications Setup
echo.

echo [*] Installing Filament Notifications...
call composer require filament/notifications --quiet

echo [OK] Notifications installed!
echo.
echo Next steps:
echo   1. Add to your Filament action/component:
echo.
echo      Notification::make()
echo        -^>title('Success!')
echo        -^>body('Operation completed.')
echo        -^>success()
echo        -^>send();
echo.

call git add composer.json composer.lock
call git commit -m "feat: install filament notifications" --quiet

pause
goto MAIN_MENU

:SETUP_API_DOCS
cls
echo [*] API Documentation Setup (Scribe)
echo.

echo [*] Installing Scribe for API documentation...
call composer require --dev knuckleswtf/scribe --quiet

echo [*] Publishing Scribe config...
call php artisan scribe:init --quiet

echo [OK] Scribe installed!
echo.
echo Next: Run 'php artisan scribe:generate' to generate docs
echo Docs will be available at /docs
echo.

call git add .
call git commit -m "feat: install scribe api documentation" --quiet

pause
goto MAIN_MENU

:CREATE_DASHBOARD
cls
echo [*] Creating Demo Dashboard with Widgets...
echo.

echo [*] Creating Filament widget...
call php artisan make:filament-widget WelcomeBanner

echo [*] Creating Blade view for widget...
if not exist "resources\views\filament\widgets" mkdir resources\views\filament\widgets

(
echo ^<div class="p-6 bg-white dark:bg-gray-800 rounded-lg shadow"^>
echo     ^<h2 class="text-2xl font-bold mb-4"^>Welcome to Filament Admin!^</h2^>
echo     ^<p class="text-gray-600 dark:text-gray-400"^>
echo         Your professional admin panel is ready. Start by creating resources and managing your data.
echo     ^</p^>
echo ^</div^>
) > "resources\views\filament\widgets\welcome-banner.blade.php"

echo [OK] Demo dashboard widgets created!
echo.
echo Next steps:
echo   1. Add to app/Filament/Panels/AdminPanelProvider.php
echo   2. In getWidgets^(^) method, add: WelcomeBanner::class,
echo.

call git add app\Filament\Widgets
call git add resources\views\filament\widgets
call git commit -m "feat: add demo dashboard widgets" --quiet

pause
goto MAIN_MENU

:PUBLISH_ASSETS
cls
echo [*] Publishing Filament Assets...
echo.

echo [*] Running asset compilation...
call php artisan filament:install --force --quiet
call npm install --quiet
call npm run build --quiet

echo [OK] Assets published and compiled!
echo.

call git add .
call git commit -m "chore: publish filament assets" --quiet

pause
goto MAIN_MENU

:CONFIGURE_SETTINGS
cls
echo [*] Configure Filament Settings
echo.
echo Edit app\Filament\Panels\AdminPanelProvider.php to customize:
echo.
echo   1. Theme (Light/Dark):
echo      -^>darkMode(true) or -^>darkMode(false)
echo.
echo   2. Branding:
echo      -^>brandName('Your App Name')
echo      -^>logo(asset('images/logo.png'))
echo.
echo   3. Sidebar:
echo      -^>sidebarCollapsibleOnDesktop()
echo      -^>navigationIcon('heroicon-o-bars-3')
echo.
echo   4. Timezone:
echo      -^>timezone('America/Chicago')
echo.

start "" "app\Filament\Panels\AdminPanelProvider.php"

pause
goto MAIN_MENU
