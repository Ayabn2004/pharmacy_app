
<?php

header("Content-Type: application/json; charset=UTF-8");

require_once __DIR__ . "/../config/db.php";

try {

    // Récupérer les données JSON
    $data = json_decode(file_get_contents("php://input"), true);

    if (
        !is_array($data) ||
        empty($data["email"]) ||
        empty($data["password"])
    ) {
        http_response_code(400);

        echo json_encode([
            "success" => false,
            "message" => "Email and password are required"
        ]);

        exit;
    }

    $email = trim($data["email"]);
    $password = $data["password"];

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

    // Rechercher l'utilisateur avec une requête préparée
    $stmt = $pdo->prepare(
        "SELECT
            id,
            name,
            email,
            password,
            role,
            profile_image,
            address,
            latitude,
            longitude
         FROM users
         WHERE email = ?
         LIMIT 1"
    );

    $stmt->execute([$email]);

    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    // Vérifier le mot de passe
    if (
        !$user ||
        !password_verify($password, $user["password"])
    ) {
        http_response_code(401);

        echo json_encode([
            "success" => false,
            "message" => "Invalid email or password"
        ]);

        exit;
    }

    // Mettre à jour le hash si nécessaire
    if (password_needs_rehash($user["password"], PASSWORD_DEFAULT)) {

        $newHash = password_hash($password, PASSWORD_DEFAULT);

        $update = $pdo->prepare(
            "UPDATE users
             SET password = ?
             WHERE id = ?"
        );

        $update->execute([
            $newHash,
            $user["id"]
        ]);
    }

    // Générer un token sécurisé
    $token = bin2hex(random_bytes(32));

    // Stocker uniquement le hash du token
    $tokenHash = hash("sha256", $token);

    // Supprimer les sessions expirées
    $cleanup = $pdo->prepare(
        "DELETE FROM sessions
         WHERE expires_at <= NOW()"
    );

    $cleanup->execute();

    // Créer une session valable pendant 8 heures
    $session = $pdo->prepare(
        "INSERT INTO sessions (user_id, token, expires_at)
         VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 8 HOUR))"
    );

    $session->execute([
        $user["id"],
        $tokenHash
    ]);

    // Retourner les informations de l'utilisateur et le token
    echo json_encode([
        "success" => true,
        "message" => "Login successful",

        "user" => [
            "id" => (int)$user["id"],
            "name" => $user["name"],
            "email" => $user["email"],
            "role" => $user["role"],
            "profile_image" => $user["profile_image"],
            "address" => $user["address"],
            "latitude" => $user["latitude"],
            "longitude" => $user["longitude"]
        ],

        "token" => $token
    ]);

} catch (Throwable $e) {

    error_log("Login error: " . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        "success" => false,
        "message" => "Login failed"
    ]);
}

?>
