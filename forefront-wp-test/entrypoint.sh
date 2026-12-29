#!/bin/sh
set -eu
cd /var/www/html
: "${RENDER_EXTERNAL_URL:?Render HTTPS URL required}"
: "${FF_WP_APP_PASSWORD:?Set high-entropy test Application Password}"
case "$RENDER_EXTERNAL_URL" in https://*) ;; *) exit 2 ;; esac
# Source image files, including the SQLite drop-in, are installed on first boot.
if [ ! -f wp-includes/version.php ]; then cp -a /usr/src/wordpress/. /var/www/html/; fi
mkdir -p /var/lib/forefront-wp wp-content/mu-plugins
cp /usr/local/share/forefront-read-only.php wp-content/mu-plugins/forefront-read-only.php
chown -R www-data:www-data /var/www/html /var/lib/forefront-wp
chmod 700 /var/lib/forefront-wp
if [ ! -f wp-config.php ]; then
  wp config create --allow-root --dbname=forefront --dbuser=unused --dbpass=unused --dbhost=localhost --skip-check --extra-php <<'PHP'
define('DB_PATH', '/var/lib/forefront-wp/site.sqlite');
define('WP_HOME', getenv('RENDER_EXTERNAL_URL'));
define('WP_SITEURL', getenv('RENDER_EXTERNAL_URL'));
define('WP_ENVIRONMENT_TYPE', 'staging');
define('DISALLOW_FILE_EDIT', true);
define('DISALLOW_FILE_MODS', true);
if (isset($_SERVER['HTTP_X_FORWARDED_PROTO']) && $_SERVER['HTTP_X_FORWARDED_PROTO'] === 'https') { $_SERVER['HTTPS']='on'; }
PHP
fi
if ! wp core is-installed --allow-root >/dev/null 2>&1; then
  php -r 'echo bin2hex(random_bytes(32)), PHP_EOL;' | wp core install --allow-root --url="$RENDER_EXTERNAL_URL" --title="Fieldwork — disposable Forefront test" --admin_user=staging_admin --admin_email=staging@example.invalid --skip-email --prompt=admin_password >/dev/null
  wp eval-file /usr/local/share/forefront-seed.php --allow-root
  wp option update blog_public 0 --allow-root
  wp rewrite structure '/%postname%/' --allow-root
fi
# The password is managed in Render's runtime secrets, never in code or logs.
wp eval 'if (!get_user_by("login", "forefront_editor")) { throw new Exception("Seed user missing"); }' --allow-root >/dev/null
chown -R www-data:www-data /var/www/html /var/lib/forefront-wp
cat > .htaccess <<'APACHE'
<IfModule mod_rewrite.c>
RewriteEngine On
RewriteRule .* - [E=HTTP_AUTHORIZATION:%{HTTP:Authorization}]
RewriteBase /
RewriteRule ^index\.php$ - [L]
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule . /index.php [L]
</IfModule>
<IfModule mod_headers.c>
Header always set X-Robots-Tag "noindex, nofollow"
</IfModule>
APACHE
port="${PORT:-10000}"
sed -i "s/^Listen 80$/Listen $port/" /etc/apache2/ports.conf
sed -i "s/\*:80>/\*:$port>/" /etc/apache2/sites-available/000-default.conf
exec apache2-foreground
