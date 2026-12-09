
<?php
header("Content-Type: application/json; charset=UTF-8");

require_once "../config/db.php";
require_once "../config/auth.php";

try {
    $user = authenticate($pdo);

    // Vérifier le rôle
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

    $id = filter_var($data['id'] ?? null, FILTER_VALIDATE_INT);
    $name = trim($data['name'] ?? '');
    $description = trim($data['description'] ?? '');
    $price = $data['price'] ?? null;
    $quantity = $data['quantity'] ?? null;

    // Validation
    if (
        !$id || $id <= 0 ||
        $name === '' ||
        !is_numeric($price) ||
        !is_numeric($quantity) ||
        $price < 0 ||
        $quantity < 0 ||
        (int)$quantity != $quantity
    ) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Invalid product information"
        ]);
        exit;
    }

    // Mise à jour avec une requête préparée
    $stmt = $pdo->prepare(
        "UPDATE products
         SET name = ?, description = ?, price = ?, quantity = ?
         WHERE id = ?"
    );

    $stmt->execute([
        $name,
        $description,
        $price,
        (int)$quantity,
        $id
    ]);

    // Vérifier si le produit existe
    if ($stmt->rowCount() === 0) {
        $check = $pdo->prepare(
            "SELECT id FROM products WHERE id = ?"
        );
        $check->execute([$id]);

        if (!$check->fetch()) {
            http_response_code(404);
            echo json_encode([
                "success" => false,
                "message" => "Product not found"
            ]);
            exit;
        }
    }

    echo json_encode([
        "success" => true,
        "message" => "Product updated successfully"
    ]);

} catch (Throwable $e) {
    error_log("Product update error: " . $e->getMessage());

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Server error"
    ]);
}
?>
