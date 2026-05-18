<?php
header('Content-Type: application/json');

$conn = new mysqli("localhost", "root", "", "localconnect");
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode("Database connection failed");
    exit;
}

$username = $_POST['username'] ?? '';
$email    = $_POST['email']    ?? '';
$password = $_POST['password'] ?? '';

$check = $conn->prepare("SELECT 1 FROM users WHERE email = ?");
$check->bind_param("s", $email);
$check->execute();
$check->store_result();

if ($check->num_rows > 0) {
    echo json_encode("This email already exist");
    $check->close();
    $conn->close();
    exit;
}
$check->close();

$hashed = password_hash($password, PASSWORD_DEFAULT);
$stmt = $conn->prepare("INSERT INTO users (username, email, password) VALUES (?, ?, ?)");
$stmt->bind_param("sss", $username, $email, $hashed);

if ($stmt->execute()) {
    echo json_encode("Register Successed");
} else {
    http_response_code(500);
    echo json_encode("Registration failed");
}

$stmt->close();
$conn->close();
?>
