
<?php
header("Content-Type: application/json; charset=UTF-8");

require_once "../config/db.php";
require_once "../config/auth.php";

try {
    // Vérifier l'authentification
    $user = authenticate($pdo);

    // Seul le pharmacien peut supprimer un produit
    if ($user['role'] !== 'pharmacist') {
        http_response_code(403);
        echo json_encode([
            "success" => false,
            "message" => "Access denied"
        ]);
        exit;
    }

    // Récupérer les données JSON
    $data = json_decode(file_get_contents("php://input"), true);

    if (!is_array($data)) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Invalid JSON data"
        ]);
        exit;
    }

    $id = filter_var(
        $data['id'] ?? null,
        FILTER_VALIDATE_INT
    );

    // Vérifier l'identifiant
    if (!$id || $id <= 0) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Invalid product ID"
        ]);
        exit;
    }

    // Suppression avec une requête préparée
    $stmt = $pdo->prepare(
        "DELETE FROM products WHERE id = ?"
    );

    $stmt->execute([$id]);

    // Vérifier si le produit existe
    if ($stmt->rowCount() === 0) {
        http_response_code(404);
        echo json_encode([
            "success" => false,
            "message" => "Product not found"
        ]);
        exit;
    }

    echo json_encode([
        "success" => true,
        "message" => "Product deleted successfully"
    ]);

} catch (Throwable $e) {
    error_log("Product delete error: " . $e->getMessage());

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Server error"
    ]);
}
?>
