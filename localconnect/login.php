<?php
require_once __DIR__ . '/db.php';
require_method('POST');

$f = require_post_fields(['email', 'password']);
$conn = db_connect();

$stmt = $conn->prepare("SELECT password FROM users WHERE email = ?");
$stmt->bind_param("s", $f['email']);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 1 && password_verify($f['password'], $result->fetch_assoc()['password'])) {
    api_success(true);
}

api_error('Invalid email or password', 401);
