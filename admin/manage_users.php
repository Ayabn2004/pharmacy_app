
<?php

header("Content-Type: application/json; charset=UTF-8");

require_once __DIR__ . "/../config/db.php";
require_once __DIR__ . "/../config/auth.php";

// Seul l'administrateur peut accéder à ce fichier
$admin = authenticate($pdo, "admin");

$method = $_SERVER["REQUEST_METHOD"];

$allowedRoles = ["client", "pharmacist"];

try {

    // Lire le JSON pour les méthodes qui en ont besoin
    $data = [];

    if (in_array($method, ["POST", "PUT", "DELETE"], true)) {

        $data = json_decode(
            file_get_contents("php://input"),
            true
        );

        if (!is_array($data)) {
            http_response_code(400);

            echo json_encode([
                "success" => false,
                "message" => "Invalid JSON data"
            ]);

            exit;
        }
    }

    // =================================
    // GET : afficher les utilisateurs
    // =================================
    if ($method === "GET") {

        $stmt = $pdo->prepare(
            "SELECT
                id,
                name,
                email,
                role,
                profile_image
             FROM users
             WHERE role IN ('client', 'pharmacist')
             ORDER BY id DESC
             LIMIT 200"
        );

        $stmt->execute();

        $users = $stmt->fetchAll(PDO::FETCH_ASSOC);

        foreach ($users as &$user) {

            $user["id"] = (int)$user["id"];

            // Chemin de la photo de profil
            $user["profile_image"] =
                !empty($user["profile_image"])
                ? $user["profile_image"]
                : null;
        }

        unset($user);

        echo json_encode([
            "success" => true,
            "users" => $users
        ]);

        exit;
    }

    // =================================
    // POST : ajouter un utilisateur
    // =================================
    if ($method === "POST") {

        $name = trim($data["name"] ?? "");
        $email = trim($data["email"] ?? "");
        $password = $data["password"] ?? "";
        $role = $data["role"] ?? "";

        if (
            $name === "" ||
            $email === "" ||
            !is_string($password) ||
            $password === "" ||
            $role === ""
        ) {
            http_response_code(400);

            echo json_encode([
                "success" => false,
                "message" => "All fields are required"
            ]);

            exit;
        }

        if (strlen($name) > 100) {
            http_response_code(400);

            echo json_encode([
                "success" => false,
                "message" => "Name is too long"
            ]);

            exit;
        }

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

        if (strlen($password) < 6) {
            http_response_code(400);

            echo json_encode([
                "success" => false,
                "message" => "Password must contain at least 6 characters"
            ]);

            exit;
        }

        if (!in_array($role, $allowedRoles, true)) {
            http_response_code(400);

            echo json_encode([
                "success" => false,
                "message" => "Invalid role"
            ]);

            exit;
        }

        $check = $pdo->prepare(
            "SELECT id FROM users WHERE email = ? LIMIT 1"
        );

        $check->execute([$email]);

        if ($check->fetch()) {
            http_response_code(409);

            echo json_encode([
                "success" => false,
                "message" => "Email already exists"
            ]);

            exit;
        }

        // Hacher le mot de passe
        $hashedPassword = password_hash(
            $password,
            PASSWORD_DEFAULT
        );

        $stmt = $pdo->prepare(
            "INSERT INTO users (name, email, password, role)
             VALUES (?, ?, ?, ?)"
        );

        $stmt->execute([
            $name,
            $email,
            $hashedPassword,
            $role
        ]);

        http_response_code(201);

        echo json_encode([
            "success" => true,
            "message" => "User added successfully",
            "user_id" => (int)$pdo->lastInsertId()
        ]);

        exit;
    }

    // =================================
    // PUT : modifier un utilisateur
    // =================================
    if ($method === "PUT") {

        $id = filter_var(
            $data["id"] ?? null,
            FILTER_VALIDATE_INT
        );

        $name = trim($data["name"] ?? "");
        $email = trim($data["email"] ?? "");
        $role = $data["role"] ?? "";
        $password = $data["password"] ?? "";

        if (
            !$id || $id <= 0 ||
            $name === "" ||
            $email === "" ||
            $role === ""
        ) {
            http_response_code(400);

            echo json_encode([
                "success" => false,
                "message" => "Required fields are missing"
            ]);

            exit;
        }

        if (strlen($name) > 100) {
            http_response_code(400);

            echo json_encode([
                "success" => false,
                "message" => "Name is too long"
            ]);

            exit;
        }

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

        if (!in_array($role, $allowedRoles, true)) {
            http_response_code(400);

            echo json_encode([
                "success" => false,
                "message" => "Invalid role"
            ]);

            exit;
        }

        if (!is_string($password)) {
            http_response_code(400);

            echo json_encode([
                "success" => false,
                "message" => "Invalid password"
            ]);

            exit;
        }

        // Vérifier que l'utilisateur existe
        $check = $pdo->prepare(
            "SELECT id FROM users
             WHERE id = ?
             AND role IN ('client', 'pharmacist')"
        );

        $check->execute([$id]);

        if (!$check->fetch()) {
            http_response_code(404);

            echo json_encode([
                "success" => false,
                "message" => "User not found"
            ]);

            exit;
        }

        // Vérifier que l'email n'est pas utilisé
        $checkEmail = $pdo->prepare(
            "SELECT id FROM users
             WHERE email = ? AND id != ?
             LIMIT 1"
        );

        $checkEmail->execute([$email, $id]);

        if ($checkEmail->fetch()) {
            http_response_code(409);

            echo json_encode([
                "success" => false,
                "message" => "Email already exists"
            ]);

            exit;
        }

        // Modifier également le mot de passe si fourni
        if ($password !== "") {

            if (strlen($password) < 6) {
                http_response_code(400);

                echo json_encode([
                    "success" => false,
                    "message" => "Password must contain at least 6 characters"
                ]);

                exit;
            }

            $hashedPassword = password_hash(
                $password,
                PASSWORD_DEFAULT
            );

            $stmt = $pdo->prepare(
                "UPDATE users
                 SET name = ?, email = ?, password = ?, role = ?
                 WHERE id = ?"
            );

            $stmt->execute([
                $name,
                $email,
                $hashedPassword,
                $role,
                $id
            ]);

        } else {

            $stmt = $pdo->prepare(
                "UPDATE users
                 SET name = ?, email = ?, role = ?
                 WHERE id = ?"
            );

            $stmt->execute([
                $name,
                $email,
                $role,
                $id
            ]);
        }

        echo json_encode([
            "success" => true,
            "message" => "User updated successfully"
        ]);

        exit;
    }

    // =================================
    // DELETE : supprimer un utilisateur
    // =================================
    if ($method === "DELETE") {

        $id = filter_var(
            $data["id"] ?? null,
            FILTER_VALIDATE_INT
        );

        if (!$id || $id <= 0) {
            http_response_code(400);

            echo json_encode([
                "success" => false,
                "message" => "Invalid user ID"
            ]);

            exit;
        }

        $pdo->beginTransaction();

        // Récupérer la photo avant suppression
        $check = $pdo->prepare(
            "SELECT id, profile_image
             FROM users
             WHERE id = ?
             AND role IN ('client', 'pharmacist')"
        );

        $check->execute([$id]);

        $existingUser = $check->fetch(PDO::FETCH_ASSOC);

        if (!$existingUser) {
            $pdo->rollBack();

            http_response_code(404);

            echo json_encode([
                "success" => false,
                "message" => "User not found"
            ]);

            exit;
        }

        // Supprimer les sessions de cet utilisateur
        $stmt = $pdo->prepare(
            "DELETE FROM sessions WHERE user_id = ?"
        );

        $stmt->execute([$id]);

        // Supprimer l'utilisateur
        $stmt = $pdo->prepare(
            "DELETE FROM users
             WHERE id = ?
             AND role IN ('client', 'pharmacist')"
        );

        $stmt->execute([$id]);

        if ($stmt->rowCount() !== 1) {
            throw new RuntimeException("Unable to delete user");
        }

        $pdo->commit();

        // Supprimer la photo après validation de la suppression
        $profileImage = $existingUser["profile_image"] ?? null;

        if (
            !empty($profileImage) &&
            strpos($profileImage, "uploads/profiles/") === 0
        ) {
            $fileName = basename($profileImage);

            $filePath = __DIR__ . "/../uploads/profiles/" . $fileName;

            if (is_file($filePath)) {
                unlink($filePath);
            }
        }

        echo json_encode([
            "success" => true,
            "message" => "User deleted successfully"
        ]);

        exit;
    }

    // =================================
    // Méthode HTTP non autorisée
    // =================================
    http_response_code(405);

    echo json_encode([
        "success" => false,
        "message" => "Method not allowed"
    ]);

} catch (Throwable $e) {

    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    error_log("Manage users error: " . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        "success" => false,
        "message" => "User operation failed"
    ]);
}

?>
