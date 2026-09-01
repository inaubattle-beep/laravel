# Laravel Admin Panel Setup Guide

> A comprehensive guide to setting up a professional admin panel for your Laravel application using **Filament** (recommended) or **Voyager**.

## 📋 Quick Comparison

| Feature | Filament | Voyager | Custom |
|---------|----------|---------|--------|
| Setup Time | ~2 minutes | ~1 minute | 2-3 weeks |
| Learning Curve | Moderate | Minimal | Steep |
| Customization | Excellent | Limited | Unlimited |
| Modern Stack | ✅ Laravel 11 | ⚠️ Older | ✅ Whatever you choose |
| Support | Active Community | Mature | Self-reliant |
| CRUD Generation | Automatic | Automatic | Manual |
| Permission Integration | Native (Spatie) | Built-in | Roll your own |
| UI/UX | Professional | Basic | Custom |

---

## 🎯 Recommendation: **Filament**

### Why Filament?

✅ **Modern & Maintained**: Built for Laravel 11+, actively developed  
✅ **Spatie Integration**: Works seamlessly with `spatie/laravel-permission` (already in your setup)  
✅ **Rapid Development**: Auto-generate resources in seconds  
✅ **Professional UI**: Beautiful admin dashboard out of the box  
✅ **Extensible**: Customizable without touching core code  
✅ **Component-Based**: Use Livewire for reactive interfaces  

### Why NOT Custom?

❌ **Time-intensive**: 2-3 weeks vs 2 minutes  
❌ **Reinvent the wheel**: Authentication, authorization, CRUD forms  
❌ **Security burden**: You're responsible for vulnerabilities  
❌ **Maintenance**: Must update your code as Laravel evolves  

---

## 🚀 Installation Method 1: Automatic (Recommended)

### During New Project Setup

```bash
# Windows (PowerShell)
.\laravel-master-setup.ps1
# Select: [1] New Project Setup
# When prompted for Admin Panel: [1] Filament

# Windows (Batch)
laravel-master-setup.bat
# Select: 1 (NEW_PROJECT)
# When prompted: [1] Filament

# Linux/Mac (Bash)
bash laravel-master-setup.sh
# Select: 1
# When prompted: [1] Filament
```

This will:
- ✅ Create Laravel project
- ✅ Install Filament
- ✅ Generate User resource
- ✅ Commit to Git

**Access your admin panel**: `http://localhost:8000/admin`

---

## 🛠️ Installation Method 2: Advanced Configuration

After installing Filament via the master setup, run the advanced setup script:

### Windows (PowerShell)
```powershell
.\filament-setup.ps1
```

### Windows (Batch)
```batch
filament-setup.bat
```

### Linux/Mac (Bash)
```bash
bash filament-setup.sh
```

### Features Available:
- **[1] Generate Admin Resources**: Auto-create CRUD for User, Post, Category, Tag
- **[2] Configure Permissions**: Set up roles (admin, editor, viewer)
- **[3] Enable Notifications**: Add browser notification support
- **[4] Setup API Documentation**: Generate Scribe API docs
- **[5] Create Demo Dashboard**: Sample widgets & welcome banner
- **[6] Publish Assets**: Compile theme assets
- **[7] Configure Settings**: Customize branding, theme, timezone

---

## 📦 Installation Method 3: Manual Setup

If you prefer more control:

```bash
# Install Filament
composer require filament/filament

# Initialize admin panel
php artisan filament:install --panels=admin

# Generate User resource
php artisan make:filament-resource User --generate

# Build assets
npm install && npm run build

# Run migrations
php artisan migrate

# Commit
git add .
git commit -m "feat: install filament admin panel"
```

---

## 🔐 Next Steps: Security & Permissions

### 1. Create Admin User

```bash
php artisan tinker
```

```php
User::create([
    'name' => 'Admin',
    'email' => 'admin@example.com',
    'password' => bcrypt('password'),
]);
```

### 2. Setup Roles (Using Spatie Permission)

In `php artisan tinker`:

```php
use Spatie\Permission\Models\Role, Permission;

// Create roles
$admin = Role::firstOrCreate(['name' => 'admin']);
$editor = Role::firstOrCreate(['name' => 'editor']);
$viewer = Role::firstOrCreate(['name' => 'viewer']);

// Create permissions
Permission::firstOrCreate(['name' => 'view_dashboard']);
Permission::firstOrCreate(['name' => 'manage_users']);
Permission::firstOrCreate(['name' => 'manage_posts']);

// Assign permissions to roles
$admin->givePermissionTo(['view_dashboard', 'manage_users', 'manage_posts']);
$editor->givePermissionTo(['view_dashboard', 'manage_posts']);
$viewer->givePermissionTo(['view_dashboard']);

// Assign role to user
$user = User::find(1);
$user->assignRole('admin');
```

### 3. Protect Routes with Middleware

In your Filament Resource:

```php
public static function canAccess(): bool
{
    return auth()->user()?->hasRole('admin');
}
```

---

## 🎨 Customization Examples

### Change Admin Panel Theme

**File**: `app/Filament/Panels/AdminPanelProvider.php`

```php
->darkMode(true)  // Enable dark mode
->brandName('My Admin')
->logo(asset('images/logo.svg'))
->favicon(asset('images/favicon.ico'))
```

### Add Custom Admin Resource

```bash
php artisan make:filament-resource Post --generate
```

This creates:
- `app/Filament/Resources/PostResource.php` - Resource definition
- `app/Filament/Resources/PostResource/Pages/ListPosts.php` - List page
- `app/Filament/Resources/PostResource/Pages/CreatePost.php` - Create form
- `app/Filament/Resources/PostResource/Pages/EditPost.php` - Edit form

### Add Dashboard Widget

```bash
php artisan make:filament-widget StatisticsWidget
```

Then add to `AdminPanelProvider.php`:

```php
public function getWidgets(): array
{
    return [
        StatisticsWidget::class,
    ];
}
```

---

## 🆚 Voyager Alternative

If you prefer zero-config CRUD:

```bash
composer require tcg/voyager
php artisan voyager:install --with-dummy-data
```

**Pros**: Instant BREAD (Browse, Read, Edit, Add, Delete)  
**Cons**: Limited customization, older codebase

Access at: `http://localhost:8000/admin`

---

## 📚 Resources

### Official Documentation
- [Filament Docs](https://filamentphp.com/docs)
- [Voyager Docs](https://voyager.devdojo.com/)
- [Spatie Permission](https://spatie.be/docs/laravel-permission/v6/introduction)

### Filament Ecosystem
- [Filament Plugins](https://filament.directory/)
- [Filament Shield](https://github.com/bezhanSalleh/filament-shield) - Auto RBAC
- [Filament Auditing](https://filament.directory/plugins/awcodes-curator)

---

## 🐛 Troubleshooting

### Issue: Admin panel not accessible at /admin

**Solution**: Run migrations and clear cache

```bash
php artisan migrate
php artisan optimize:clear
php artisan serve
```

### Issue: Database tables don't exist

**Solution**: Run migrations manually

```bash
php artisan migrate --seed
```

### Issue: Assets not loading (CSS/JS broken)

**Solution**: Rebuild assets

```bash
npm install
npm run build
php artisan optimize
```

### Issue: Can't create admin user

**Solution**: Use artisan command

```bash
php artisan make:filament-user
```

---

## 📝 CI/CD Integration

### GitHub Actions Example

```yaml
name: Deploy Admin Panel

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup PHP
        uses: shivammathur/setup-php@v2
        with:
          php-version: 8.2
      
      - name: Install Dependencies
        run: |
          composer install --no-dev --optimize-autoloader
          npm install && npm run build
      
      - name: Run Migrations
        run: php artisan migrate --force
      
      - name: Publish Filament Assets
        run: php artisan filament:install --force
```

---

## ✅ Checklist

- [ ] Admin panel installed (Filament or Voyager)
- [ ] Admin user created
- [ ] Roles & permissions configured (Spatie)
- [ ] Resources generated (Users, Posts, etc.)
- [ ] Theme customized (branding, colors)
- [ ] Notifications enabled
- [ ] Middleware protecting admin routes
- [ ] Assets compiled & cached
- [ ] Tested in production environment
- [ ] Documented access URLs & credentials

---

## 🎓 What's Next?

After admin panel setup, consider:

1. **API Layer**: Expose admin functionality via API (Laravel Sanctum)
2. **Audit Trail**: Track admin actions (Spatie Activity Log)
3. **Two-Factor Auth**: Secure admin accounts (Filament Shield)
4. **Custom Dashboard**: Create KPI widgets for your business
5. **Bulk Actions**: Add batch operations for common tasks

---

**For questions or issues, refer to the official documentation or check the script comments.**
