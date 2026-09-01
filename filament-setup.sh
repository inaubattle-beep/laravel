#!/bin/bash

# =========================================================================
# Name:     Filament Admin Panel Advanced Setup (Bash/Linux)
# Purpose:  Enhanced Filament admin panel configuration with resources,
#           roles, permissions, and productivity features.
# Author:   Antigravity
# =========================================================================

# --- COLORS ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# --- CONFIGURATION ---
ADMIN_EMAIL="admin@example.com"
ADMIN_NAME="Administrator"
THEME="dark"
ENABLE_NOTIFICATIONS="yes"
ENABLE_ACTIVITY_LOG="yes"

# --- HELPER FUNCTIONS ---

info() { echo -e "${CYAN}[*] $1${NC}"; }
success() { echo -e "${GREEN}[OK] $1${NC}"; }
warn() { echo -e "${YELLOW}[!] $1${NC}"; }
error() { echo -e "${RED}[ERROR] $1${NC}"; }

show_menu() {
    clear
    echo -e "${BOLD}${CYAN}====================================================${NC}"
    echo -e "${BOLD}${CYAN}   FILAMENT ADVANCED SETUP (Linux/Bash Edition)    ${NC}"
    echo -e "${BOLD}${CYAN}====================================================${NC}"
    echo ""
    echo "  [1]  Generate Admin Resources    - Create CRUD resources"
    echo "  [2]  Configure Permissions       - Set up roles & abilities"
    echo "  [3]  Enable Notifications        - Add browser notifications"
    echo "  [4]  Setup API Documentation     - Generate Scribe docs"
    echo "  [5]  Create Demo Dashboard       - Sample widgets"
    echo "  [6]  Publish Assets              - Compile theme assets"
    echo "  [7]  Configure Settings          - Theme, notifications, etc"
    echo "  [0]  Exit"
    echo ""
    read -rp "Choose an option: " choice
    
    case $choice in
        1) generate_admin_resources ;;
        2) configure_permissions ;;
        3) enable_notifications ;;
        4) setup_api_documentation ;;
        5) create_demo_dashboard ;;
        6) publish_assets ;;
        7) configure_settings ;;
        0) exit 0 ;;
        *) warn "Invalid choice. Try again."; show_menu ;;
    esac
}

generate_admin_resources() {
    clear
    info "Admin Resource Generator"
    echo ""
    echo "Select resources to generate:"
    echo "  [1] User Management"
    echo "  [2] Post/Article Management"
    echo "  [3] Category Management"
    echo "  [4] Tag Management"
    echo "  [5] All (User, Post, Category, Tag)"
    echo "  [6] Custom (Enter model name)"
    echo ""
    read -rp "Enter choice: " res_choice
    
    case $res_choice in
        1)
            info "Creating User Management resource..."
            php artisan make:filament-resource User --generate --force
            success "User resource generated!"
            ;;
        2)
            info "Creating Post Management resource..."
            php artisan make:filament-resource Post --generate --force
            success "Post resource generated!"
            ;;
        3)
            info "Creating Category Management resource..."
            php artisan make:filament-resource Category --generate --force
            success "Category resource generated!"
            ;;
        4)
            info "Creating Tag Management resource..."
            php artisan make:filament-resource Tag --generate --force
            success "Tag resource generated!"
            ;;
        5)
            info "Creating all resources..."
            php artisan make:filament-resource User --generate --force
            php artisan make:filament-resource Post --generate --force
            php artisan make:filament-resource Category --generate --force
            php artisan make:filament-resource Tag --generate --force
            success "All resources generated!"
            ;;
        6)
            read -rp "Enter model name (e.g., Product): " model_name
            info "Creating $model_name resource..."
            php artisan make:filament-resource "$model_name" --generate --force
            success "$model_name resource generated!"
            ;;
        *)
            warn "Invalid choice."
            ;;
    esac
    
    git add .
    git commit -m "feat: generate filament admin resources" --quiet
    
    read -rp "Press enter to return to menu..."
    show_menu
}

configure_permissions() {
    clear
    info "Permissions & Roles Configuration"
    echo ""
    
    info "Installing Spatie Permission package..."
    composer require spatie/laravel-permission --quiet
    
    info "Publishing migrations and config..."
    php artisan vendor:publish --provider="Spatie\Permission\PermissionServiceProvider" --force --quiet
    
    info "Creating roles..."
    cat << 'EOF'

Run the following in 'php artisan tinker':

use Spatie\Permission\Models\Role;

Role::firstOrCreate(['name' => 'admin', 'guard_name' => 'web']);
Role::firstOrCreate(['name' => 'editor', 'guard_name' => 'web']);
Role::firstOrCreate(['name' => 'viewer', 'guard_name' => 'web']);

EOF
    
    success "Permissions configured!"
    warn "Now run 'php artisan tinker' to assign permissions to roles."
    echo ""
    
    git add .
    git commit -m "feat: configure spatie permissions and roles" --quiet
    
    read -rp "Press enter to return to menu..."
    show_menu
}

enable_notifications() {
    clear
    info "Browser Notifications Setup"
    echo ""
    
    info "Installing Filament Notifications..."
    composer require filament/notifications --quiet
    
    success "Notifications installed!"
    cat << 'EOF'

Next steps:
  1. Add to your Filament action/component:

     Notification::make()
       ->title('Success!')
       ->body('Operation completed.')
       ->success()
       ->send();

EOF
    
    git add composer.json composer.lock
    git commit -m "feat: install filament notifications" --quiet
    
    read -rp "Press enter to return to menu..."
    show_menu
}

setup_api_documentation() {
    clear
    info "API Documentation Setup (Scribe)"
    echo ""
    
    info "Installing Scribe for API documentation..."
    composer require --dev knuckleswtf/scribe --quiet
    
    info "Publishing Scribe config..."
    php artisan scribe:init --quiet
    
    success "Scribe installed!"
    cat << 'EOF'

Next: Run 'php artisan scribe:generate' to generate docs
Docs will be available at /docs

EOF
    
    git add .
    git commit -m "feat: install scribe api documentation" --quiet
    
    read -rp "Press enter to return to menu..."
    show_menu
}

create_demo_dashboard() {
    clear
    info "Creating Demo Dashboard with Widgets..."
    echo ""
    
    info "Creating Filament widget..."
    php artisan make:filament-widget WelcomeBanner
    
    info "Creating Blade view for widget..."
    mkdir -p resources/views/filament/widgets
    
    cat > resources/views/filament/widgets/welcome-banner.blade.php << 'EOF'
<div class="p-6 bg-white dark:bg-gray-800 rounded-lg shadow">
    <h2 class="text-2xl font-bold mb-4">Welcome to Filament Admin!</h2>
    <p class="text-gray-600 dark:text-gray-400">
        Your professional admin panel is ready. Start by creating resources and managing your data.
    </p>
</div>
EOF
    
    success "Demo dashboard widgets created!"
    cat << 'EOF'

Next steps:
  1. Add to app/Filament/Panels/AdminPanelProvider.php
  2. In getWidgets() method, add: WelcomeBanner::class,

EOF
    
    git add app/Filament/Widgets
    git add resources/views/filament/widgets
    git commit -m "feat: add demo dashboard widgets" --quiet
    
    read -rp "Press enter to return to menu..."
    show_menu
}

publish_assets() {
    clear
    info "Publishing Filament Assets..."
    echo ""
    
    info "Running asset compilation..."
    php artisan filament:install --force --quiet
    npm install --quiet
    npm run build --quiet
    
    success "Assets published and compiled!"
    echo ""
    
    git add .
    git commit -m "chore: publish filament assets" --quiet
    
    read -rp "Press enter to return to menu..."
    show_menu
}

configure_settings() {
    clear
    info "Configure Filament Settings"
    echo ""
    echo "Edit app/Filament/Panels/AdminPanelProvider.php to customize:"
    echo ""
    echo "  1. Theme (Light/Dark):"
    echo "     ->darkMode(true) or ->darkMode(false)"
    echo ""
    echo "  2. Branding:"
    echo "     ->brandName('Your App Name')"
    echo "     ->logo(asset('images/logo.png'))"
    echo ""
    echo "  3. Sidebar:"
    echo "     ->sidebarCollapsibleOnDesktop()"
    echo "     ->navigationIcon('heroicon-o-bars-3')"
    echo ""
    echo "  4. Timezone:"
    echo "     ->timezone('America/Chicago')"
    echo ""
    
    read -rp "Press enter to open file in editor (or enter to return to menu)..." answer
    
    if [ -z "$answer" ] || [ "$answer" == "y" ] || [ "$answer" == "Y" ]; then
        ${EDITOR:-nano} app/Filament/Panels/AdminPanelProvider.php
    fi
    
    show_menu
}

# --- MAIN LOOP ---

show_menu
