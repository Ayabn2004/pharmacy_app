
<?php

// Récupérer le token Bearer envoyé dans la requête
function getBearerToken() {

    $authorization = $_SERVER["HTTP_AUTHORIZATION"] ?? "";

    // Solution de secours si Apache ne transmet pas directement le header
    if (empty($authorization) && function_exists("getallheaders")) {

        $headers = getallheaders();

        foreach ($headers as $key => $value) {
            if (strtolower($key) === "authorization") {
                $authorization = $value;
                break;
            }
        }
    }

    // Vérifier le format Bearer TOKEN
    if (!preg_match('/^Bearer\s+(\S+)$/i', trim($authorization), $matches)) {

        http_response_code(401);

        echo json_encode([
            "success" => false,
            "message" => "Authentication token required"
        ]);

        exit;
    }

    return $matches[1];
}


// Vérifier le token et le rôle de l'utilisateur
function authenticate($pdo, $requiredRole = null) {

    $token = getBearerToken();

    // Comparer le hash du token avec celui stocké dans la base
    $tokenHash = hash("sha256", $token);

    $stmt = $pdo->prepare(
        "SELECT users.id, users.name, users.role
         FROM sessions
         INNER JOIN users ON sessions.user_id = users.id
         WHERE sessions.token = ?
         AND sessions.expires_at > NOW()
         LIMIT 1"
    );

    $stmt->execute([$tokenHash]);

    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    // Vérifier l'existence et la validité du token
    if (!$user) {

        http_response_code(401);

        echo json_encode([
            "success" => false,
            "message" => "Invalid or expired token"
        ]);

        exit;
    }

    // Vérifier le rôle si nécessaire
    if ($requiredRole !== null && $user["role"] !== $requiredRole) {

        http_response_code(403);

        echo json_encode([
            "success" => false,
            "message" => "Access denied"
        ]);

        exit;
    }

    return $user;
}

?>
