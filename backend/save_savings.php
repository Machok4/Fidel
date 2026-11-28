<?php
require "db.php";

$user_id = (int)($_POST['user_id'] ?? 0);
$goal    = trim($_POST['goal'] ?? '');
$amount  = (float)($_POST['amount'] ?? 0);
$date    = $_POST['saved_date'] ?? '';

if ($user_id <= 0 || $goal === '' || $amount <= 0 || $date === '') {
    echo json_encode(["success" => 0, "message" => "Please fill in all fields (are you logged in?)"]);
    exit;
}

$stmt = $conn->prepare(
    "INSERT INTO savings (user_id, goal, amount, saved_date) VALUES (?, ?, ?, ?)"
);
if (!$stmt) {
    echo json_encode(["success" => 0, "message" => "Database error: " . $conn->error]);
    exit;
}

$stmt->bind_param("isds", $user_id, $goal, $amount, $date);

if ($stmt->execute()) {
    echo json_encode(["success" => 1, "message" => "Savings added"]);
} else {
    echo json_encode(["success" => 0, "message" => "Could not save: " . $stmt->error]);
}