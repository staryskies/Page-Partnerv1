FROM wordpress:php8.3-apache
RUN apt-get update && apt-get install -y --no-install-recommends curl unzip libsqlite3-dev \
 && (php -m | grep -qi '^pdo_sqlite$' || docker-php-ext-install pdo_sqlite) \
 && (php -m | grep -qi '^sqlite3$' || docker-php-ext-install sqlite3) \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o /usr/local/bin/wp \
 && chmod 755 /usr/local/bin/wp \
 && curl -fsSL https://downloads.wordpress.org/plugin/sqlite-database-integration.latest-stable.zip -o /tmp/sqlite.zip \
 && unzip -q /tmp/sqlite.zip -d /usr/src/wordpress/wp-content/plugins/ \
 && rm /tmp/sqlite.zip \
 && cp /usr/src/wordpress/wp-content/plugins/sqlite-database-integration/db.copy /usr/src/wordpress/wp-content/db.php \
 && sed -i "s#'{SQLITE_IMPLEMENTATION_FOLDER_PATH}'#__DIR__.'/plugins/sqlite-database-integration'#g;s#{SQLITE_PLUGIN}#sqlite-database-integration/load.php#g" /usr/src/wordpress/wp-content/db.php \
 && a2enmod rewrite headers
COPY seed.php /usr/local/share/forefront-seed.php
COPY read-only.php /usr/local/share/forefront-read-only.php
COPY entrypoint.sh /usr/local/bin/forefront-entrypoint
RUN chmod 755 /usr/local/bin/forefront-entrypoint
ENTRYPOINT ["/usr/local/bin/forefront-entrypoint"]
