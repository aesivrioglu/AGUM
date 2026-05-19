<?php
require_once __DIR__ . '/db.php';
require_method('POST');

$buildingId = intval($_POST['buildingId'] ?? 0);
$classId    = intval($_POST['classId']    ?? 0);
$comment    = trim($_POST['comment']      ?? '');

if ($buildingId <= 0 || $classId <= 0) {
    api_error('Invalid buildingId or classId', 422);
}
if ($comment === '') {
    api_error('Comment cannot be empty', 422);
}

$conn = db_connect();

$stmt = $conn->prepare(
    "INSERT INTO comments (building_id, class_id, comment) VALUES (?, ?, ?)"
);
$stmt->bind_param("iis", $buildingId, $classId, $comment);

if (!$stmt->execute()) {
    api_error('Failed to add comment', 500);
}

$stmt->close();
$conn->close();

api_success(true);
