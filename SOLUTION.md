# Admin Panel Access Solution for OTServer

## Problem Analysis
Based on my analysis of the OTServer Docker setup, I've identified that there's a configuration mismatch causing admin panel access issues.

## Key Findings
1. The database shows that the admin account exists with type=5 (correct permission level)
2. Configuration files indicate `access_admin_panel` should be 5 
3. However, there's a discrepancy between two configuration files:
   - `docker/web/config.php`: `access_admin_panel = 9999`
   - `web_site/config/config.php`: `access_admin_panel = 5`

## Root Cause
The admin panel access permission level is set to 9999 in the Docker config, but the actual account has type=5. This mismatch prevents access to the admin panel.

## Solution Steps

### Step 1: Fix Configuration Discrepancy
Update `docker/web/config.php` to match the correct value:
```php
$config['site']['access_admin_panel'] = 5;
```

### Step 2: Verify Account Permissions
Confirm your account has proper permissions:
```sql
SELECT name, type FROM accounts WHERE name = 'admin';
```
The `type` should be 5 for admin access.

### Step 3: Access Admin Panel
After logging in with your admin account:
1. Navigate to the main website
2. Look for an "Admin Panel" link in the navigation menu
3. If you don't see it, check if there's a direct URL like: `http://localhost/adminpanel.php`

### Step 4: Troubleshooting

#### Issue: Still can't access admin panel
1. Clear your browser cache and cookies
2. Try logging out and logging back in
3. Restart the Docker containers:
   ```
   docker-compose down
   docker-compose up -d
   ```

#### Issue: Wrong permission level
If your account type is not 5:
```sql
UPDATE accounts SET type = 5 WHERE name = 'admin';
```

## Verification Steps

1. Confirm admin account exists and has type=5:
   ```bash
   docker-compose exec otserver-db mysql -u root -p"deluxe50" otserv -e "SELECT name, type FROM accounts WHERE name='admin';"
   ```

2. Verify configuration values match:
   ```bash
   grep "access_admin_panel" docker/web/config.php
   grep "access_admin_panel" web_site/config/config.php
   ```

3. Test site access at http://localhost

## Additional Notes
- Make sure to restart Docker containers after making configuration changes
- The default permission level for admin access is 5
- Super admin access requires permission level 9999
- If you're still having issues, check the web server error logs in Docker:
  ```
  docker-compose logs otserver-web
  ```