<?php
require_once __DIR__ . '/db.php';
require_method('GET');

$classId = intval($_GET['classId'] ?? 0);
if ($classId <= 0) {
    api_error('Invalid classId', 422);
}

$conn = db_connect();

$stmt = $conn->prepare(
    "SELECT `date`, `start_time`, `end_time`, `class_name`
     FROM `reservation`
     WHERE `classes_id` = ? AND `class_status` = 'NotAvailable'
     ORDER BY `date`, `start_time`"
);
$stmt->bind_param("i", $classId);
$stmt->execute();
$result = $stmt->get_result();

$data = [];
while ($row = $result->fetch_assoc()) {
    $data[] = $row;
}

$stmt->close();
$conn->close();

api_success($data);
