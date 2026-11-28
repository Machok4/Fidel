<?php
require "db.php";

$user_id  = (int)($_POST['user_id'] ?? 0);
$title    = trim($_POST['title'] ?? '');
$category = trim($_POST['category'] ?? '');
$amount   = (float)($_POST['amount'] ?? 0);
$date     = $_POST['expense_date'] ?? '';

if ($user_id <= 0 || $title === '' || $category === '' || $amount <= 0 || $date === '') {
    echo json_encode(["success" => 0, "message" => "Please fill in all fields (are you logged in?)"]);
    exit;
}

$stmt = $conn->prepare(
    "INSERT INTO expenses (user_id, title, category, amount, expense_date) VALUES (?, ?, ?, ?, ?)"
);
if (!$stmt) {
    echo json_encode(["success" => 0, "message" => "Database error: " . $conn->error]);
    exit;
}

$stmt->bind_param("issds", $user_id, $title, $category, $amount, $date);

if ($stmt->execute()) {
    echo json_encode(["success" => 1, "message" => "Expense saved"]);
} else {
    echo json_encode(["success" => 0, "message" => "Could not save: " . $stmt->error]);
}