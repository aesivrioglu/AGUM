<?php
require_once __DIR__ . '/db.php';
require_method('POST');

$f = require_post_fields(['event_name', 'description', 'data_time']);
$conn = db_connect();

$stmt = $conn->prepare(
    "INSERT INTO events (event_name, description, data_time) VALUES (?, ?, ?)"
);
$stmt->bind_param("sss", $f['event_name'], $f['description'], $f['data_time']);

if (!$stmt->execute()) {
    api_error('Failed to create event: ' . $stmt->error, 500);
}

$stmt->close();
$conn->close();

api_success(true);
