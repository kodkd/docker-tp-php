<?php
$version = getenv("APP_VERSION") ?: "1.0.0";
$image = getenv("IMAGE_VERSION") ?: "dev";
$hostname = gethostname();
?>
<!doctype html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <title>TP Docker PHP</title>
  <style>body{font-family:Arial;margin:3rem;line-height:1.5} code{background:#eee;padding:.2rem} .new{border-left:4px solid #2e7d32;padding:.5rem 1rem;background:#eef7ee}</style>
</head>
<body>
  <h1>Mon application PHP conteneurisée avec Apache</h1>
  <p>Version applicative : <strong><?= htmlspecialchars($version) ?></strong></p>
  <p>Version de l'image : <strong><?= htmlspecialchars($image) ?></strong></p>
<?php if ($image !== "dev" && version_compare($image, "1.1.0", ">=")): ?>
  <p class="new">Nouveauté 1.1.0 : la page d'information est mise en avant. <a href="/info.php">Voir les informations</a></p>
<?php endif; ?>
  <p>Conteneur : <code><?= htmlspecialchars($hostname) ?></code></p>
  <p>Date du serveur : <?= date("Y-m-d H:i:s") ?></p>
  <p>Version PHP : <?= phpversion() ?></p>
</body>
</html>
