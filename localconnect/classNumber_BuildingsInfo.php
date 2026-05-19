<?php
require_once __DIR__ . '/db.php';
require_method('GET');

$conn = db_connect();

$result = $conn->query(
    "SELECT b.building_id, b.NAME, b.imageURL, b.TYPE,
            GROUP_CONCAT(c.class_name ORDER BY c.class_name) AS classNames
     FROM buildings b
     LEFT JOIN exmpclasses c ON b.building_id = c.building_id
     GROUP BY b.building_id
     ORDER BY b.building_id"
);

$buildings = [];
while ($row = $result->fetch_assoc()) {
    $buildings[] = [
        'buildingId' => (int) $row['building_id'],
        'name'       => $row['NAME'],
        'imageURL'   => $row['imageURL'],
        'type'       => $row['TYPE'],
        'classNames' => $row['classNames'] !== null
            ? explode(",", $row['classNames'])
            : [],
    ];
}

$conn->close();

api_success($buildings);
