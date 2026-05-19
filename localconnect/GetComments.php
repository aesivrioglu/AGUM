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
    "SELECT comment, created_at
     FROM comments
     WHERE building_id = ? AND class_id = ?
     ORDER BY created_at ASC"
);
$stmt->bind_param("ii", $buildingId, $classId);
$stmt->execute();
$result = $stmt->get_result();

$comments = [];
while ($row = $result->fetch_assoc()) {
    $comments[] = [
        'text'      => $row['comment'],
        'timestamp' => $row['created_at'],
    ];
}

$stmt->close();
$conn->close();

api_success($comments);
