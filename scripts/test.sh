#!/bin/sh
set -eu
url="http://127.0.0.1:$HTTP_PORT"
curl -fsS "$url/" | grep -F "$VERSION" >/dev/null
curl -fsS "http://127.0.0.1:$MAIL_PORT/api/v1/messages" >/dev/null
docker compose exec -T -u www-data web sh -ec '
  test -f /var/www/documents/install.lock
  test "$(cat custom/ecommerceng/VERSION)" = 14.0.77
  php -r "require \"custom/ecommerceng/vendor/autoload.php\";"
  probe=$(mktemp custom/.write-test.XXXXXX)
  rm "$probe"
  find custom -path custom/ecommerceng -prune -o -name "*.php" -exec php -l {} +
'
docker compose exec -T -u www-data web php <<'PHP'
<?php
define('NOLOGIN', 1);
require '/var/www/html/main.inc.php';
foreach (['modulebuilder', 'ecommerceng'] as $name) {
    if (!isModEnabled($name)) {
        throw new RuntimeException("Module inactif : $name");
    }
}
PHP
echo "Dolibarr $VERSION, modules, écriture et Mailpit vérifiés."
