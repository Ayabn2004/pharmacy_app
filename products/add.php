
<?php
header("Content-Type: application/json");

require_once "../config/db.php";
require_once "../config/auth.php";

try {
    $user = authenticate($pdo);

    if ($user['role'] !== 'pharmacist') {
        http_response_code(403);
        echo json_encode([
            "success" => false,
            "message" => "Access denied"
        ]);
        exit;
    }

    $data = json_decode(file_get_contents("php://input"), true);
    if (!is_array($data)) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Invalid JSON data"
        ]);
        exit;
    }

    $name = trim($data['name'] ?? '');
    $description = trim($data['description'] ?? '');
    $price = $data['price'] ?? null;
    $quantity = $data['quantity'] ?? null;

    if ($name === '' || !is_numeric($price) ||
        !is_numeric($quantity) || $price < 0 ||
        $quantity < 0 || (int)$quantity != $quantity) {
        http_response_code(400);
        echo json_encode([
            "success" => false,
            "message" => "Invalid product information"
        ]);
        exit;
    }

    $stmt = $pdo->prepare(
        "INSERT INTO products (name, description, price, quantity)
         VALUES (?, ?, ?, ?)"
    );

    $stmt->execute([
        $name,
        $description,
        $price,
        (int)$quantity
    ]);

    echo json_encode([
        "success" => true,
        "message" => "Product added successfully",
        "id" => $pdo->lastInsertId()
    ]);

} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Server error"
    ]);
}
