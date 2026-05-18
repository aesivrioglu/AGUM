<?php
header('Content-Type: application/json');

$conn = new mysqli("localhost", "root", "", "localconnect");
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode([]);
    exit;
}

$buildingId = isset($_GET['buildingId']) ? intval($_GET['buildingId']) : 0;
$classId    = isset($_GET['classId'])    ? intval($_GET['classId'])    : 0;

$stmt = $conn->prepare(
    "SELECT comment, created_at FROM comments WHERE building_id = ? AND class_id = ?"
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

echo json_encode($comments);

$stmt->close();
$conn->close();
?>
