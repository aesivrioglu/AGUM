<?php
require_once __DIR__ . '/db.php';
require_method('PUT');

$body = file_get_contents("php://input");
$data = json_decode($body, true);

if (!is_array($data)) {
    api_error('Invalid JSON body', 400);
}

$date       = trim($data['date']       ?? '');
$start_time = trim($data['start_time'] ?? '');
$end_time   = trim($data['end_time']   ?? '');
$classes    = $data['classes'] ?? null;

if ($date === '' || $start_time === '' || $end_time === '') {
    api_error('Missing required fields: date, start_time, end_time', 422);
}
if (!is_array($classes) || count($classes) === 0) {
    api_error('classes must be a non-empty array', 422);
}

$conn = db_connect();

$stmt = $conn->prepare(
    "UPDATE reservation SET class_status = 'NotAvailable'
     WHERE date = ? AND class_name = ?
     AND (
         (start_time <= ? AND end_time > ?) OR
         (start_time < ? AND end_time >= ?) OR
         (start_time >= ? AND end_time <= ?)
     )"
);

foreach ($classes as $class_name) {
    $class_name = trim((string) $class_name);
    if ($class_name === '') continue;
    $stmt->bind_param(
        "ssssssss",
        $date, $class_name,
        $start_time, $start_time,
        $end_time,   $end_time,
        $start_time, $end_time
    );
    $stmt->execute();
}

if ($stmt->error) {
    api_error('Failed to update reservation: ' . $stmt->error, 500);
}

$stmt->close();
$conn->close();

api_success(true);
