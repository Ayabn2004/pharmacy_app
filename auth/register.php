
<?php

header("Content-Type: application/json; charset=UTF-8");

require_once __DIR__ . '/../config/db.php';

try {

    $data = json_decode(file_get_contents("php://input"), true);

    if (
        !is_array($data) ||
        empty($data["name"]) ||
        empty($data["email"]) ||
        empty($data["password"])
    ) {
        http_response_code(400);

        echo json_encode([
            "success" => false,
            "message" => "All fields are required"
        ]);

        exit;
    }

    $name = trim($data["name"]);
    $email = trim($data["email"]);
    $password = $data["password"];

    // Validate name
    if (strlen($name) > 100) {
        http_response_code(400);

        echo json_encode([
            "success" => false,
            "message" => "Name is too long"
        ]);

        exit;
    }

    // Validate email
    if (
        !filter_var($email, FILTER_VALIDATE_EMAIL) ||
        strlen($email) > 150
    ) {
        http_response_code(400);

        echo json_encode([
            "success" => false,
            "message" => "Invalid email address"
        ]);

        exit;
    }

    // Validate password
    if (strlen($password) < 8) {
        http_response_code(400);

        echo json_encode([
            "success" => false,
            "message" => "Password must contain at least 8 characters"
        ]);

        exit;
    }

    // Default role
    $role = "client";

    // Check existing email
    $check = $pdo->prepare("
        SELECT id
        FROM users
        WHERE email = ?
        LIMIT 1
    ");

    $check->execute([$email]);

    if ($check->fetch()) {

        http_response_code(409);

        echo json_encode([
            "success" => false,
            "message" => "Email already exists"
        ]);

        exit;
    }

    // Hash password
    $hashedPassword = password_hash(
        $password,
        PASSWORD_DEFAULT
    );

    // Insert user
    $stmt = $pdo->prepare("
        INSERT INTO users (name, email, password, role)
        VALUES (?, ?, ?, ?)
    ");

    $stmt->execute([
        $name,
        $email,
        $hashedPassword,
        $role
    ]);

    http_response_code(201);

    echo json_encode([
        "success" => true,
        "message" => "Registration successful",
        "user_id" => (int)$pdo->lastInsertId()
    ]);

} catch (PDOException $e) {

    error_log("Registration error: " . $e->getMessage());

    // Handle duplicate email
    if ($e->getCode() == 23000) {
        http_response_code(409);

        echo json_encode([
            "success" => false,
            "message" => "Email already exists"
        ]);
    } else {
        http_response_code(500);

        echo json_encode([
            "success" => false,
            "message" => "Registration failed"
        ]);
    }
}
