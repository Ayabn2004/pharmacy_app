
<?php
header("Content-Type: application/json; charset=UTF-8");

require_once "../config/db.php";
require_once "../config/auth.php";

// Authentifier le client
$user = authenticate($pdo, "client");

try {

    // Récupérer les commandes du client connecté
    $stmt = $pdo->prepare(
        "SELECT id, user_id, order_date, total_price, status
         FROM orders
         WHERE user_id = ?
         ORDER BY order_date DESC
         LIMIT 100"
    );

    $stmt->execute([$user["id"]]);

    $orders = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Récupérer les articles de chaque commande
    foreach ($orders as &$order) {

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

        $stmt->execute([$order["id"]]);

        $order["items"] = $stmt->fetchAll(PDO::FETCH_ASSOC);

        // Conversion des valeurs numériques
        $order["id"] = (int)$order["id"];
        $order["user_id"] = (int)$order["user_id"];
        $order["total_price"] = (float)$order["total_price"];

        foreach ($order["items"] as &$item) {
            $item["product_id"] = (int)$item["product_id"];
            $item["quantity"] = (int)$item["quantity"];
            $item["unit_price"] = (float)$item["unit_price"];
        }

        unset($item);
    }

    unset($order);

    echo json_encode([
        "success" => true,
        "orders" => $orders
    ]);

} catch (Throwable $e) {

    error_log("Get orders error: " . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        "success" => false,
        "message" => "Unable to retrieve orders"
    ]);
}
?>
