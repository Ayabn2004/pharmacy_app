
<?php
header("Content-Type: application/json; charset=UTF-8");

require_once "../config/db.php";
require_once "../config/auth.php";

// Seul un client authentifié peut créer une commande
$user = authenticate($pdo, "client");

// Récupérer les données
$data = json_decode(file_get_contents("php://input"), true);

if (!is_array($data) ||
    !isset($data["items"]) ||
    !is_array($data["items"]) ||
    empty($data["items"]) ||
    count($data["items"]) > 50) {

    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Invalid order items"
    ]);
    exit;
}

try {
    // Regrouper les produits identiques
    $quantities = [];

    foreach ($data["items"] as $item) {

        if (!is_array($item)) {
            throw new RuntimeException("Invalid order item");
        }

        $productId = filter_var(
            $item["product_id"] ?? null,
            FILTER_VALIDATE_INT
        );

        $quantity = filter_var(
            $item["quantity"] ?? null,
            FILTER_VALIDATE_INT
        );

        if (!$productId || $productId <= 0 ||
            !$quantity || $quantity <= 0) {
            throw new RuntimeException("Invalid product ID or quantity");
        }

        if (!isset($quantities[$productId])) {
            $quantities[$productId] = 0;
        }

        $quantities[$productId] += $quantity;
    }

    $pdo->beginTransaction();

    $totalPrice = 0;
    $orderItems = [];

    // Vérifier les produits et leur stock
    foreach ($quantities as $productId => $quantity) {

        $stmt = $pdo->prepare(
            "SELECT id, name, price, quantity
             FROM products
             WHERE id = ?
             FOR UPDATE"
        );

        $stmt->execute([$productId]);
        $product = $stmt->fetch();

        if (!$product) {
            throw new RuntimeException("Product not found");
        }

        if ((int)$product["quantity"] < $quantity) {
            throw new RuntimeException(
                "Insufficient stock for " . $product["name"]
            );
        }

        $unitPrice = (float)$product["price"];
        $subtotal = $unitPrice * $quantity;

        $totalPrice += $subtotal;

        $orderItems[] = [
            "product_id" => (int)$productId,
            "quantity" => $quantity,
            "unit_price" => $unitPrice
        ];
    }

    $totalPrice = round($totalPrice, 2);

    // Créer la commande pour le client authentifié
    $stmt = $pdo->prepare(
        "INSERT INTO orders (user_id, total_price, status)
         VALUES (?, ?, 'pending')"
    );

    $stmt->execute([
        $user["id"],
        $totalPrice
    ]);

    $orderId = (int)$pdo->lastInsertId();

    // Enregistrer les articles et diminuer le stock
    foreach ($orderItems as $item) {

        $stmt = $pdo->prepare(
            "INSERT INTO order_items
             (order_id, product_id, quantity, unit_price)
             VALUES (?, ?, ?, ?)"
        );

        $stmt->execute([
            $orderId,
            $item["product_id"],
            $item["quantity"],
            $item["unit_price"]
        ]);

        $stmt = $pdo->prepare(
            "UPDATE products
             SET quantity = quantity - ?
             WHERE id = ? AND quantity >= ?"
        );

        $stmt->execute([
            $item["quantity"],
            $item["product_id"],
            $item["quantity"]
        ]);

        if ($stmt->rowCount() !== 1) {
            throw new RuntimeException(
                "Unable to update product stock"
            );
        }
    }

    // Valider la transaction
    $pdo->commit();

    http_response_code(201);

    echo json_encode([
        "success" => true,
        "message" => "Order created successfully",
        "order_id" => $orderId,
        "total_price" => $totalPrice
    ]);

} catch (RuntimeException $e) {

    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    http_response_code(400);

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);

} catch (Throwable $e) {

    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log("Order creation error: " . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        "success" => false,
        "message" => "Unable to create order"
    ]);
}
?>
