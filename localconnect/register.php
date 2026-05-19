<?php
require_once __DIR__ . '/db.php';
require_method('POST');

$f = require_post_fields(['username', 'email', 'password']);

if (!filter_var($f['email'], FILTER_VALIDATE_EMAIL)) {
    api_error('Invalid email address', 422);
}
if (strlen($f['password']) < 6) {
    api_error('Password must be at least 6 characters', 422);
}

$conn = db_connect();

$check = $conn->prepare("SELECT 1 FROM users WHERE email = ?");
$check->bind_param("s", $f['email']);
$check->execute();
$check->store_result();
if ($check->num_rows > 0) {
    api_error('Email already registered', 409);
}
$check->close();

$hashed = password_hash($f['password'], PASSWORD_DEFAULT);
$stmt = $conn->prepare("INSERT INTO users (username, email, password) VALUES (?, ?, ?)");
$stmt->bind_param("sss", $f['username'], $f['email'], $hashed);

if (!$stmt->execute()) {
    api_error('Registration failed', 500);
}

api_success(true);
