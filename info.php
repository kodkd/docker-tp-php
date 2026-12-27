<?php
$infos = [
    "Application" => "tp-docker-php",
    "Description" => "Application pédagogique PHP servie par Apache",
    "Version applicative" => getenv("APP_VERSION") ?: "1.0.0",
    "Version de l'image" => getenv("IMAGE_VERSION") ?: "dev",
    "Version PHP" => PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION,
    "Conteneur" => gethostname(),
];
?>
<!doctype html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <title>Informations - TP Docker PHP</title>
  <style>body{font-family:Arial;margin:3rem} td,th{border:1px solid #ccc;padding:.4rem .8rem;text-align:left} table{border-collapse:collapse}</style>
</head>
<body>
  <h1>Informations sur l'application</h1>
  <table>
<?php foreach ($infos as $nom => $valeur): ?>
    <tr><th><?= htmlspecialchars($nom) ?></th><td><?= htmlspecialchars($valeur) ?></td></tr>
<?php endforeach; ?>
  </table>
  <p><a href="/">Retour à l'accueil</a></p>
</body>
</html>
