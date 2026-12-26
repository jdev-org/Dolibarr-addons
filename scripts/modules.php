<?php
define('NOLOGIN', 1);
define('NOCSRFCHECK', 1);
require '/var/www/html/main.inc.php';
require_once DOL_DOCUMENT_ROOT.'/core/lib/admin.lib.php';
if ($user->fetch('', 'admin') <= 0) {
    throw new RuntimeException('Compte local admin introuvable');
}
$user->getrights();
foreach (['modModuleBuilder', 'modECommerceNg'] as $module) {
    if (!isModEnabled(strtolower(substr($module, 3)))) {
        $result = activateModule($module);
        if (!empty($result['errors']) || empty($result['nbmodules'])) {
            throw new RuntimeException($module.' '.implode(', ', $result['errors']));
        }
    }
    echo "$module actif\n";
}
