<?php
header('Content-Type: application/json');

$conn = new mysqli("localhost", "root", "", "localconnect");
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode(['error' => 'Database connection failed']);
    exit;
}

$classId = isset($_GET['classId']) ? intval($_GET['classId']) : 0;

$stmt = $conn->prepare(
    "SELECT `date`, `start_time`, `end_time`, `class_name`
     FROM `reservation`
     WHERE `classes_id` = ? AND `class_status` = 'NotAvailable'"
);
$stmt->bind_param("i", $classId);
$stmt->execute();
$result = $stmt->get_result();

$data = [];
while ($row = $result->fetch_assoc()) {
    $data[] = $row;
}

echo json_encode($data);

$stmt->close();
$conn->close();
?>
