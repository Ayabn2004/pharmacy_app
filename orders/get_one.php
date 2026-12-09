
<?php
header("Content-Type: application/json; charset=UTF-8");

require_once "../config/db.php";
require_once "../config/auth.php";

// Authentifier le client
$user = authenticate($pdo, "client");

// Récupérer l'identifiant de la commande
$id = filter_var(
    $_GET["id"] ?? null,
    FILTER_VALIDATE_INT
);

if (!$id || $id <= 0) {

    http_response_code(400);

    echo json_encode([
        "success" => false,
        "message" => "Valid order ID is required"
    ]);

    exit;
}

try {

    // Rechercher uniquement une commande appartenant au client
    $stmt = $pdo->prepare(
        "SELECT id, user_id, order_date, total_price, status
         FROM orders
         WHERE id = ? AND user_id = ?
         LIMIT 1"
    );

    $stmt->execute([
        $id,
        $user["id"]
    ]);

    $order = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$order) {

        http_response_code(404);

        echo json_encode([
            "success" => false,
            "message" => "Order not found"
        ]);

        exit;
    }

    // Récupérer les produits de cette commande
    $stmt = $pdo->prepare(
        "SELECT
            order_items.product_id,
            products.name AS product_name,
            order_items.quantity,
            order_items.unit_price
         FROM order_items
         JOIN products
            ON order_items.product_id = products.id
         WHERE order_items.order_id = ?"
    );

    $stmt->execute([$id]);

    $items = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Conversion des valeurs numériques
    $order["id"] = (int)$order["id"];
    $order["user_id"] = (int)$order["user_id"];
    $order["total_price"] = (float)$order["total_price"];

    foreach ($items as &$item) {

        $item["product_id"] = (int)$item["product_id"];
        $item["quantity"] = (int)$item["quantity"];
        $item["unit_price"] = (float)$item["unit_price"];
    }

    unset($item);

    $order["items"] = $items;

    echo json_encode([
        "success" => true,
        "order" => $order
    ]);

} catch (Throwable $e) {

    error_log("Get order details error: " . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        "success" => false,
        "message" => "Unable to retrieve order details"
    ]);
}
?>
