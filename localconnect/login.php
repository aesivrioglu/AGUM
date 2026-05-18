<?php
header('Content-Type: application/json');

$conn = new mysqli("localhost", "root", "", "localconnect");
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode("Database connection failed");
    exit;
}

$email    = $_POST['email']    ?? '';
$password = $_POST['password'] ?? '';

$stmt = $conn->prepare("SELECT password FROM users WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 1 && password_verify($password, $result->fetch_assoc()['password'])) {
    echo json_encode("success");
} else {
    echo json_encode("Please enter correct values or register");
}

$stmt->close();
$conn->close();
?>
