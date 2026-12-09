
<?php

header("Content-Type: application/json");

require_once "../config/db.php";
require_once "../config/auth.php";

$user = authenticate($pdo);

$id = filter_var(
    $_GET["id"] ?? null,
    FILTER_VALIDATE_INT
);

if (!$id || $id <= 0) {

    http_response_code(400);

    echo json_encode([
        "success" => false,
        "message" => "Valid product ID is required"
    ]);

    exit;
}

$stmt = $pdo->prepare(
    "SELECT id, name, description, price, quantity
     FROM products
     WHERE id = ?"
);

$stmt->execute([$id]);

$product = $stmt->fetch();

if (!$product) {

    http_response_code(404);

    echo json_encode([
        "success" => false,
        "message" => "Product not found"
    ]);

    exit;
}

echo json_encode([
    "success" => true,
    "product" => $product
]);

?>
