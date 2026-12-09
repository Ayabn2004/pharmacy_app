
<?php
header("Content-Type: application/json");

require_once "../config/db.php";
require_once "../config/auth.php";

try {
    $user = authenticate($pdo);

    $sql = "SELECT id, name, description, price, quantity
            FROM products";

    if ($user['role'] === 'client') {
        $sql .= " WHERE quantity > 0";
    }

    $sql .= " ORDER BY id DESC LIMIT 200";

    $stmt = $pdo->prepare($sql);
    $stmt->execute();

    echo json_encode([
        "success" => true,
        "products" => $stmt->fetchAll(PDO::FETCH_ASSOC)
    ]);

} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Unable to retrieve products"
    ]);
}
