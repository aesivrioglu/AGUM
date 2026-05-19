<?php
require_once __DIR__ . '/db.php';
require_method('GET');

$conn = db_connect();

$result = $conn->query(
    "SELECT event_id, event_name, description, data_time
     FROM events
     ORDER BY data_time DESC"
);

$events = [];
while ($row = $result->fetch_assoc()) {
    $events[] = $row;
}

$conn->close();

api_success($events);
