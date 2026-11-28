<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

// Browsers send an OPTIONS "preflight" check first; just answer it
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// PHP 8.1+ throws exceptions on SQL errors by default; this makes
// our "if ($stmt->execute())" error messages work as written
mysqli_report(MYSQLI_REPORT_OFF);

$conn = new mysqli("localhost", "root", "", "acs_314");
if ($conn->connect_error) {
    echo json_encode(["success" => 0, "message" => "Database connection failed"]);
    exit;
}