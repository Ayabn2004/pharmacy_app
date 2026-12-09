
<?php

require_once "config/db.php";

$name = "Admin";
$email = "admin@pharmacy.com";
$password = "Admin123456";
$role = "admin";

// Check if admin already exists
$check = $pdo->prepare(
    "SELECT id FROM users WHERE email = ?"
);

$check->execute([$email]);

if ($check->fetch()) {
    exit("Admin already exists");
}

// Hash password
$hashedPassword = password_hash(
    $password,
    PASSWORD_DEFAULT
);

// Insert admin into database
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

echo "Admin created successfully";

?>
