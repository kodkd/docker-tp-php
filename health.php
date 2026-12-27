<?php
header("Content-Type: application/json");
echo json_encode([
    "status" => "ok",
    "version" => getenv("IMAGE_VERSION") ?: "dev",
    "time" => date(DATE_ATOM),
]);
