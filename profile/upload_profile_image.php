
<?php

header('Content-Type: application/json; charset=UTF-8');

// CORS - Flutter Web
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Authorization, Content-Type, Accept');
header('Access-Control-Allow-Methods: POST, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode([
        'success' => false,
        'message' => 'Méthode non autorisée'
    ]);
    exit;
}

// Connexion à la base de données
require_once __DIR__ . '/../config/db.php';

// Fonction de réponse JSON
function respond($status, $data) {
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}

// Vérifier PDO
if (!isset($pdo) || !($pdo instanceof PDO)) {
    respond(500, [
        'success' => false,
        'message' => 'Connexion PDO indisponible'
    ]);
}

// 1. Récupérer le token Bearer
$headers = function_exists('getallheaders')
    ? getallheaders()
    : [];

$authorization = $headers['Authorization']
    ?? $headers['authorization']
    ?? $_SERVER['HTTP_AUTHORIZATION']
    ?? '';

if (!preg_match('/Bearer\s+(.+)/i', $authorization, $matches)) {
    respond(401, [
        'success' => false,
        'message' => 'Token manquant'
    ]);
}

$token = trim($matches[1]);

if ($token === '') {
    respond(401, [
        'success' => false,
        'message' => 'Token vide'
    ]);
}

// 2. Vérifier la session avec SHA-256
$hashedToken = hash('sha256', $token);

try {

    $stmt = $pdo->prepare(
        'SELECT users.id, users.profile_image
         FROM users
         INNER JOIN sessions
         ON sessions.user_id = users.id
         WHERE sessions.token = ?
         LIMIT 1'
    );

    $stmt->execute([$hashedToken]);

    $user = $stmt->fetch(PDO::FETCH_ASSOC);

} catch (PDOException $e) {

    respond(500, [
        'success' => false,
        'message' => 'Erreur de vérification de session'
    ]);
}

if (!$user) {
    respond(401, [
        'success' => false,
        'message' => 'Session invalide ou expirée'
    ]);
}

$userId = (int) $user['id'];

// 3. Vérifier le fichier envoyé
if (!isset($_FILES['profile_image'])) {
    respond(400, [
        'success' => false,
        'message' => 'Champ profile_image absent'
    ]);
}

$file = $_FILES['profile_image'];

if ($file['error'] !== UPLOAD_ERR_OK) {
    respond(400, [
        'success' => false,
        'message' => 'Erreur upload fichier : ' . $file['error']
    ]);
}

// 4. Vérifier la taille (maximum 5 Mo)
if ($file['size'] > 5 * 1024 * 1024) {
    respond(400, [
        'success' => false,
        'message' => 'Image trop grande : maximum 5 Mo'
    ]);
}

// 5. Vérifier le type réel de l'image
$imageInfo = getimagesize($file['tmp_name']);

if ($imageInfo === false) {
    respond(400, [
        'success' => false,
        'message' => 'Le fichier envoyé n’est pas une image valide'
    ]);
}

// Formats autorisés
$allowedMimeTypes = [
    'image/jpeg' => 'jpg',
    'image/png'  => 'png',
    'image/webp' => 'webp'
];

$mimeType = $imageInfo['mime'];

if (!isset($allowedMimeTypes[$mimeType])) {
    respond(400, [
        'success' => false,
        'message' => 'Format accepté : JPG, PNG ou WEBP'
    ]);
}

$extension = $allowedMimeTypes[$mimeType];

// 6. Créer le dossier de stockage
$uploadDirectory = __DIR__ . '/../uploads/profiles/';

if (!is_dir($uploadDirectory)) {

    if (!mkdir($uploadDirectory, 0755, true)) {
        respond(500, [
            'success' => false,
            'message' => 'Impossible de créer le dossier images'
        ]);
    }
}

// 7. Générer un nom de fichier unique
$fileName = 'profile_' . $userId . '_' .
    bin2hex(random_bytes(8)) . '.' . $extension;

$destination = $uploadDirectory . $fileName;

// 8. Déplacer le fichier uploadé
if (!move_uploaded_file($file['tmp_name'], $destination)) {
    respond(500, [
        'success' => false,
        'message' => 'Impossible de déplacer le fichier uploadé'
    ]);
}

// Chemin relatif à enregistrer dans la base de données
$relativePath = 'uploads/profiles/' . $fileName;

// 9. Mettre à jour la base de données
try {

    $pdo->beginTransaction();

    $update = $pdo->prepare(
        'UPDATE users
         SET profile_image = ?
         WHERE id = ?'
    );

    $update->execute([
        $relativePath,
        $userId
    ]);

    // Récupérer les données actualisées
    $select = $pdo->prepare(
        'SELECT
            id,
            name,
            email,
            role,
            address,
            latitude,
            longitude,
            profile_image
         FROM users
         WHERE id = ?
         LIMIT 1'
    );

    $select->execute([$userId]);

    $updatedUser = $select->fetch(PDO::FETCH_ASSOC);

    if (!$updatedUser) {
        throw new Exception(
            'Utilisateur introuvable après UPDATE'
        );
    }

    // Valider la transaction
    $pdo->commit();

    // 10. Supprimer l'ancienne photo
    $oldImage = $user['profile_image'] ?? null;

    if (
        $oldImage &&
        strpos($oldImage, 'uploads/profiles/') === 0 &&
        $oldImage !== $relativePath
    ) {

        $oldFile = __DIR__ . '/../' . $oldImage;

        if (is_file($oldFile)) {
            @unlink($oldFile);
        }
    }

    // 11. Retourner la réponse
    respond(200, [
        'success' => true,
        'message' => 'Photo de profil mise à jour',
        'user' => $updatedUser
    ]);

} catch (Throwable $e) {

    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }

    // Supprimer la nouvelle image si la mise à jour échoue
    if (is_file($destination)) {
        @unlink($destination);
    }

    respond(500, [
        'success' => false,
        'message' => 'Erreur lors de la mise à jour de profile_image'
    ]);
}

?>
