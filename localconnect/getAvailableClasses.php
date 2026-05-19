<?php
require_once __DIR__ . '/db.php';
require_method('GET');

$f = require_get_fields(['date', 'start_time', 'end_time']);
$conn = db_connect();

$stmt = $conn->prepare(
    "SELECT class_name FROM reservation
     WHERE date = ? AND class_status = 'Available'
     AND (
         (start_time <= ? AND end_time > ?) OR
         (start_time < ? AND end_time >= ?) OR
         (start_time >= ? AND end_time <= ?)
     )"
);
$stmt->bind_param(
    "sssssss",
    $f['date'],
    $f['start_time'], $f['start_time'],
    $f['end_time'],   $f['end_time'],
    $f['start_time'], $f['end_time']
);
$stmt->execute();
$result = $stmt->get_result();

$classes = [];
while ($row = $result->fetch_assoc()) {
    $classes[] = $row['class_name'];
}

$stmt->close();
$conn->close();

api_success($classes);
