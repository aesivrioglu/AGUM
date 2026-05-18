<?php
header('Content-Type: application/json');

$conn = new mysqli("localhost", "root", "", "localconnect");
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode(['error' => 'Database connection failed']);
    exit;
}

$buildingId = isset($_POST['buildingId']) ? intval($_POST['buildingId']) : 0;
$classId    = isset($_POST['classId'])    ? intval($_POST['classId'])    : 0;
$comment    = $_POST['comment'] ?? '';

$stmt = $conn->prepare(
    "INSERT INTO comments (building_id, class_id, comment) VALUES (?, ?, ?)"
);
$stmt->bind_param("iis", $buildingId, $classId, $comment);

if ($stmt->execute()) {
    echo json_encode(['success' => true]);
} else {
    http_response_code(500);
    echo json_encode(['error' => $conn->error]);
}

$stmt->close();
$conn->close();
?>
