# =========================================================================
# Name:     Filament Admin Panel Advanced Setup (PowerShell)
# Purpose:  Enhanced Filament admin panel configuration with resources,
#           roles, permissions, and productivity features.
# Author:   Antigravity
# =========================================================================

# --- CONFIGURATION ---
$Global:AdminEmail = "admin@example.com"
$Global:AdminName = "Administrator"
$Global:Theme = "dark"  # light or dark
$Global:EnableNotifications = "yes"
$Global:EnableActivityLog = "yes"
$Global:EnableApiDocumentation = "yes"

# --- HELPER FUNCTIONS ---

function Write-Info($msg) { Write-Host "[*] $msg" -ForegroundColor Cyan }
function Write-Success($msg) { Write-Host "[OK] $msg" -ForegroundColor Green }
function Write-Warn($msg) { Write-Host "[!] $msg" -ForegroundColor Yellow }
function Write-Error($msg) { Write-Host "[ERROR] $msg" -ForegroundColor Red }

# --- MAIN MENU ---

function Show-Menu {
    Clear-Host
    Write-Host "====================================================" -ForegroundColor Cyan
    Write-Host "   FILAMENT ADVANCED SETUP (Windows Edition)         " -ForegroundColor Cyan
    Write-Host "====================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  [1]  Generate Admin Resources    - Create CRUD resources"
    Write-Host "  [2]  Configure Permissions       - Set up roles & abilities"
    Write-Host "  [3]  Enable Notifications        - Add browser notifications"
    Write-Host "  [4]  Setup API Documentation     - Generate Scribe docs"
    Write-Host "  [5]  Create Demo Dashboard       - Sample widgets"
    Write-Host "  [6]  Publish Assets              - Compile theme assets"
    Write-Host "  [7]  Configure Settings          - Theme, notifications, etc"
    Write-Host "  [0]  Exit"
    Write-Host ""
    Write-Host "Choose an option: "
}

function Generate-AdminResources {
    Clear-Host
    Write-Info "Admin Resource Generator"
    Write-Host ""
    Write-Host "Select resources to generate:"
    Write-Host "  [1] User Management"
    Write-Host "  [2] Post/Article Management"
    Write-Host "  [3] Category Management"
    Write-Host "  [4] Tag Management"
    Write-Host "  [5] All (User, Post, Category, Tag)"
    Write-Host "  [6] Custom (Enter model name)"
    Write-Host ""
    
    $choice = Read-Host "Enter choice"
    
    switch ($choice) {
        "1" {
            Write-Info "Creating User Management resource..."
            php artisan make:filament-resource User --generate --force
            Write-Success "User resource generated!"
        }
        "2" {
            Write-Info "Creating Post Management resource..."
            php artisan make:filament-resource Post --generate --force
            Write-Success "Post resource generated!"
        }
        "3" {
            Write-Info "Creating Category Management resource..."
            php artisan make:filament-resource Category --generate --force
            Write-Success "Category resource generated!"
        }
        "4" {
            Write-Info "Creating Tag Management resource..."
            php artisan make:filament-resource Tag --generate --force
            Write-Success "Tag resource generated!"
        }
        "5" {
            Write-Info "Creating all resources..."
            php artisan make:filament-resource User --generate --force
            php artisan make:filament-resource Post --generate --force
            php artisan make:filament-resource Category --generate --force
            php artisan make:filament-resource Tag --generate --force
            Write-Success "All resources generated!"
        }
        "6" {
            $modelName = Read-Host "Enter model name (e.g., Product)"
            Write-Info "Creating $modelName resource..."
            php artisan make:filament-resource $modelName --generate --force
            Write-Success "$modelName resource generated!"
        }
        default { Write-Warn "Invalid choice." }
    }
    
    git add .
    git commit -m "feat: generate filament admin resources" --quiet
    
    Read-Host "Press enter to return to menu..."
}

function Configure-Permissions {
    Clear-Host
    Write-Info "Permissions & Roles Configuration"
    Write-Host ""
    
    Write-Info "Installing Spatie Permission package (if not already installed)..."
    composer require spatie/laravel-permission --quiet
    
    Write-Info "Publishing migrations and config..."
    php artisan vendor:publish --provider="Spatie\Permission\PermissionServiceProvider" --force --quiet
    
    Write-Info "Creating roles..."
    php artisan tinker --execute="
        \`\`\`php
        use Spatie\Permission\Models\Role, Permission;
        
        Role::firstOrCreate(['name' => 'admin', 'guard_name' => 'web']);
        Role::firstOrCreate(['name' => 'editor', 'guard_name' => 'web']);
        Role::firstOrCreate(['name' => 'viewer', 'guard_name' => 'web']);
        
        echo 'Roles created: admin, editor, viewer';
        \`\`\`
    "
    
    Write-Success "Permissions configured!"
    Write-Warn "Run 'php artisan tinker' to manually assign permissions to roles as needed."
    
    git add .
    git commit -m "feat: configure spatie permissions and roles" --quiet
    
    Read-Host "Press enter to return to menu..."
}

function Enable-Notifications {
    Clear-Host
    Write-Info "Browser Notifications Setup"
    Write-Host ""
    
    Write-Info "Installing Filament Notifications..."
    composer require filament/notifications --quiet
    
    Write-Success "Notifications installed!"
    Write-Host ""
    Write-Host "Next steps:"
    Write-Host "  1. Add to your Filament action/component:"
    Write-Host "     Notification::make()"
    Write-Host "       ->title('Success!')"
    Write-Host "       ->body('Operation completed.')"
    Write-Host "       ->success()"
    Write-Host "       ->send();"
    Write-Host ""
    
    git add composer.json composer.lock
    git commit -m "feat: install filament notifications" --quiet
    
    Read-Host "Press enter to return to menu..."
}

function Setup-ApiDocumentation {
    Clear-Host
    Write-Info "API Documentation Setup (Scribe)"
    Write-Host ""
    
    Write-Info "Installing Scribe for API documentation..."
    composer require --dev knuckleswtf/scribe --quiet
    
    Write-Info "Publishing Scribe config..."
    php artisan scribe:init --quiet
    
    Write-Success "Scribe installed!"
    Write-Host ""
    Write-Host "Next: Run 'php artisan scribe:generate' to generate docs"
    Write-Host "Docs will be available at /docs"
    Write-Host ""
    
    git add .
    git commit -m "feat: install scribe api documentation" --quiet
    
    Read-Host "Press enter to return to menu..."
}

function Create-DemoDashboard {
    Clear-Host
    Write-Info "Creating Demo Dashboard with Widgets..."
    Write-Host ""
    
    Write-Info "Creating dashboard controller..."
    $dashboardCode = @"
<?php

namespace App\Filament\Widgets;

use Filament\Widgets\Widget;

class WelcomeBanner extends Widget
{
    protected static string `$view = 'filament.widgets.welcome-banner';

    protected int | string | array `$columnSpan = 'full';
}
"@

    $dashboardCode | Out-File -Encoding UTF8 -FilePath "app/Filament/Widgets/WelcomeBanner.php"
    
    Write-Info "Creating Blade view for widget..."
    New-Item -Path "resources/views/filament/widgets" -ItemType Directory -Force | Out-Null
    
    $bladeCode = @"
<div class="p-6 bg-white dark:bg-gray-800 rounded-lg shadow">
    <h2 class="text-2xl font-bold mb-4">Welcome to Filament Admin!</h2>
    <p class="text-gray-600 dark:text-gray-400">
        Your professional admin panel is ready. Start by creating resources and managing your data.
    </p>
</div>
"@

    $bladeCode | Out-File -Encoding UTF8 -FilePath "resources/views/filament/widgets/welcome-banner.blade.php"
    
    Write-Success "Demo dashboard widgets created!"
    Write-Host ""
    Write-Host "Add to your panel provider in:"
    Write-Host "  app/Filament/Panels/AdminPanelProvider.php"
    Write-Host ""
    Write-Host "In the getWidgets() method:"
    Write-Host "  return ["
    Write-Host "      WelcomeBanner::class,"
    Write-Host "  ];"
    Write-Host ""
    
    git add app/Filament/Widgets
    git add resources/views/filament/widgets
    git commit -m "feat: add demo dashboard widgets" --quiet
    
    Read-Host "Press enter to return to menu..."
}

function Publish-Assets {
    Clear-Host
    Write-Info "Publishing Filament Assets..."
    Write-Host ""
    
    Write-Info "Running asset compilation..."
    php artisan filament:install --force --quiet
    npm install --quiet
    npm run build --quiet
    
    Write-Success "Assets published and compiled!"
    
    git add .
    git commit -m "chore: publish filament assets" --quiet
    
    Read-Host "Press enter to return to menu..."
}

function Configure-Settings {
    Clear-Host
    Write-Info "Configure Filament Settings"
    Write-Host ""
    Write-Host "Edit app/Filament/Panels/AdminPanelProvider.php to customize:"
    Write-Host ""
    Write-Host "  1. Theme (Light/Dark):"
    Write-Host "     ->darkMode(true) or ->darkMode(false)"
    Write-Host ""
    Write-Host "  2. Branding:"
    Write-Host "     ->brandName('Your App Name')"
    Write-Host "     ->logo(asset('images/logo.png'))"
    Write-Host ""
    Write-Host "  3. Sidebar:"
    Write-Host "     ->sidebarCollapsibleOnDesktop()"
    Write-Host "     ->navigationIcon('heroicon-o-bars-3')"
    Write-Host ""
    Write-Host "  4. Timezone:"
    Write-Host "     ->timezone('America/Chicago')"
    Write-Host ""
    
    Write-Host "Opening AdminPanelProvider.php in default editor..."
    Start-Process "app\Filament\Panels\AdminPanelProvider.php"
    
    Read-Host "Press enter to return to menu..."
}

# --- MAIN LOOP ---

:MAIN_MENU
Show-Menu
$choice = Read-Host ""

switch ($choice) {
    "1" { Generate-AdminResources; goto MAIN_MENU }
    "2" { Configure-Permissions; goto MAIN_MENU }
    "3" { Enable-Notifications; goto MAIN_MENU }
    "4" { Setup-ApiDocumentation; goto MAIN_MENU }
    "5" { Create-DemoDashboard; goto MAIN_MENU }
    "6" { Publish-Assets; goto MAIN_MENU }
    "7" { Configure-Settings; goto MAIN_MENU }
    "0" { exit }
    default { Write-Warn "Invalid choice. Try again."; goto MAIN_MENU }
}
