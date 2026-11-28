<?php
require "db.php";

$user_id = (int)($_POST['user_id'] ?? 0);
$balance = $_POST['balance'] ?? '';

if ($user_id <= 0) {
    echo json_encode(["success" => 0, "message" => "Please log in first"]);
    exit;
}
if (!is_numeric($balance) || (float)$balance < 0 || (float)$balance > 9999999999) {
    echo json_encode(["success" => 0, "message" => "Enter a valid amount"]);
    exit;
}

$b = (float)$balance;

$stmt = $conn->prepare("UPDATE users SET balance = ? WHERE id = ?");
if (!$stmt) {
    echo json_encode(["success" => 0, "message" => "Database error: " . $conn->error]);
    exit;
}
$stmt->bind_param("di", $b, $user_id);

if ($stmt->execute()) {
    echo json_encode(["success" => 1, "message" => "Total updated", "balance" => $b]);
} else {
    echo json_encode(["success" => 0, "message" => "Could not save: " . $stmt->error]);
}