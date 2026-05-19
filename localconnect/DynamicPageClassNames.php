<?php
require_once __DIR__ . '/db.php';
require_method('GET');

$buildingId = intval($_GET['buildingId'] ?? 0);
$classId    = intval($_GET['classId']    ?? 0);

if ($buildingId <= 0 || $classId <= 0) {
    api_error('Invalid buildingId or classId', 422);
}

$conn = db_connect();

$stmt = $conn->prepare(
    "SELECT class_name FROM exmpclasses WHERE building_id = ? AND class_id = ?"
);
$stmt->bind_param("ii", $buildingId, $classId);
$stmt->execute();
$result = $stmt->get_result();

if ($row = $result->fetch_assoc()) {
    api_success(['class_name' => $row['class_name']]);
}

api_error('Class not found', 404);
