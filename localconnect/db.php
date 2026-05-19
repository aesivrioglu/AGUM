<?php
// Shared database helper — include this in every endpoint

function db_connect(): mysqli {
    $conn = new mysqli("localhost", "root", "", "localconnect");
    if ($conn->connect_error) {
        api_error('Database connection failed', 500);
    }
    return $conn;
}

function api_success(mixed $data): never {
    header('Content-Type: application/json');
    echo json_encode(['data' => $data]);
    exit;
}

function api_error(string $message, int $httpCode = 400): never {
    http_response_code($httpCode);
    header('Content-Type: application/json');
    echo json_encode(['error' => $message]);
    exit;
}

function require_method(string ...$allowed): void {
    if (!in_array($_SERVER['REQUEST_METHOD'], $allowed, true)) {
        api_error('Method not allowed', 405);
    }
}

function require_post_fields(array $fields): array {
    $values = [];
    foreach ($fields as $field) {
        $val = trim($_POST[$field] ?? '');
        if ($val === '') {
            api_error("Missing required field: $field", 422);
        }
        $values[$field] = $val;
    }
    return $values;
}

function require_get_fields(array $fields): array {
    $values = [];
    foreach ($fields as $field) {
        $val = trim($_GET[$field] ?? '');
        if ($val === '') {
            api_error("Missing required query param: $field", 422);
        }
        $values[$field] = $val;
    }
    return $values;
}
