<?php

header("Content-Type: application/json; charset=UTF-8");

require_once __DIR__ . '/../config/db.php';

try {

    // 1. Vérifier le token
    $headers = function_exists("getallheaders")
        ? getallheaders()
        : [];

    $authHeader = $headers["Authorization"]
        ?? $headers["authorization"]
        ?? $_SERVER["HTTP_AUTHORIZATION"]
        ?? "";

    if (!preg_match('/Bearer\s+(.+)/i', $authHeader, $matches)) {
        http_response_code(401);
        throw new Exception("Authorization token required");
    }

    $token = trim($matches[1]);
    $hashedToken = hash("sha256", $token);

    // 2. Identifier l'utilisateur
    $stmt = $pdo->prepare("
        SELECT users.*
        FROM users
        INNER JOIN sessions
        ON users.id = sessions.user_id
        WHERE sessions.token = ?
    ");

    $stmt->execute([$hashedToken]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$user) {
        http_response_code(401);
        throw new Exception("Invalid session");
    }

    // 3. Récupérer les données JSON
    $data = json_decode(file_get_contents("php://input"), true);

    if (!is_array($data)) {
        throw new Exception("Invalid request data");
    }

    $name = trim($data["name"] ?? "");
    $email = trim($data["email"] ?? "");

    $currentPassword = $data["current_password"] ?? "";
    $newPassword = $data["new_password"] ?? "";

    $address = $data["address"] ?? null;
    $latitude = $data["latitude"] ?? null;
    $longitude = $data["longitude"] ?? null;

    // 4. Vérifier les informations obligatoires
    if ($name === "" || $email === "") {
        throw new Exception("Name and email are required");
    }

    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        throw new Exception("Invalid email address");
    }

    // 5. Vérifier l'unicité de l'email
    $checkEmail = $pdo->prepare("
        SELECT id
        FROM users
        WHERE email = ? AND id != ?
    ");

    $checkEmail->execute([
        $email,
        $user["id"]
    ]);

    if ($checkEmail->fetch()) {
        throw new Exception("Email already exists");
    }

    // 6. Vérifier le mot de passe
    $password = $user["password"];

    if ($newPassword !== "") {

        if ($currentPassword === "") {
            throw new Exception("Current password required");
        }

        if (!password_verify(
            $currentPassword,
            $user["password"]
        )) {
            throw new Exception("Current password is incorrect");
        }

        if (strlen($newPassword) < 6) {
            throw new Exception(
                "Password must contain at least 6 characters"
            );
        }

        $password = password_hash(
            $newPassword,
            PASSWORD_DEFAULT
        );
    }

    // 7. Vérifier les coordonnées GPS
    if ($latitude !== null) {

        if (!is_numeric($latitude) ||
            $latitude < -90 ||
            $latitude > 90) {

            throw new Exception("Invalid latitude");
        }
    }

    if ($longitude !== null) {

        if (!is_numeric($longitude) ||
            $longitude < -180 ||
            $longitude > 180) {

            throw new Exception("Invalid longitude");
        }
    }

    // Vérifier que les deux coordonnées sont fournies ensemble
    if (($latitude === null) !== ($longitude === null)) {
        throw new Exception("Both coordinates are required");
    }

    // 8. Modifier le profil
    $update = $pdo->prepare("
        UPDATE users
        SET
            name = ?,
            email = ?,
            password = ?,
            address = ?,
            latitude = ?,
            longitude = ?
        WHERE id = ?
    ");

    $update->execute([
        $name,
        $email,
        $password,
        $address,
        $latitude,
        $longitude,
        $user["id"]
    ]);

    // 9. Récupérer les données actualisées
    $stmt = $pdo->prepare("
        SELECT
            id,
            name,
            email,
            role,
            profile_image,
            address,
            latitude,
            longitude
        FROM users
        WHERE id = ?
    ");

    $stmt->execute([$user["id"]]);

    $updatedUser = $stmt->fetch(PDO::FETCH_ASSOC);

    // 10. Retourner la réponse JSON
    echo json_encode([
        "success" => true,
        "message" => "Profile updated successfully",
        "user" => $updatedUser
    ]);

} catch (Throwable $e) {

    if (http_response_code() < 400) {
        http_response_code(400);
    }

    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
}
