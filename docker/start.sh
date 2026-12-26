#!/bin/sh
set -eu
cd /var/www/html
usermod -o -u "$DEV_UID" www-data
groupmod -o -g "$DEV_GID" www-data
chown www-data /var/www/documents
if [ ! -f /var/www/documents/install.lock ]; then
    cd install
    echo "Installation de Dolibarr…"
    php step2.php set fr_FR >/tmp/step2.log
    php step4.php fr_FR >/tmp/step4.log
    php step5.php '' '' fr_FR set admin "$ADMIN_PASSWORD" "$ADMIN_PASSWORD" 1 >/tmp/step5.log
    test -f /var/www/documents/install.lock
    chown -R www-data /var/www/documents
fi
cd /var/www/html
exec apache2-foreground
