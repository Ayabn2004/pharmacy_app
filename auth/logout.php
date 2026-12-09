
<?php

header("Content-Type: application/json; charset=UTF-8");

require_once __DIR__ . "/../config/db.php";
require_once __DIR__ . "/../config/auth.php";

try {

    // Vérifier que le token correspond à une session valide
    authenticate($pdo);

    // Récupérer le token original
    $token = getBearerToken();

    // Calculer son hash
    $tokenHash = hash("sha256", $token);

    // Supprimer la session correspondante
    $stmt = $pdo->prepare(
        "DELETE FROM sessions
         WHERE token = ?"
    );

    $stmt->execute([$tokenHash]);

    echo json_encode([
        "success" => true,
        "message" => "Logout successful"
    ]);

} catch (Throwable $e) {

    error_log("Logout error: " . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        "success" => false,
        "message" => "Logout failed"
    ]);
}

?>
