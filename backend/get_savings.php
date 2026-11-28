<?php
require "db.php";

$user_id = (int)($_GET['user_id'] ?? 0);

$stmt = $conn->prepare(
    "SELECT id, goal, amount, saved_date AS savedDate
     FROM savings WHERE user_id = ? ORDER BY saved_date DESC, id DESC"
);
if (!$stmt) {
    echo json_encode(["success" => 0, "message" => "Database error: " . $conn->error]);
    exit;
}
$stmt->bind_param("i", $user_id);
$stmt->execute();
$result = $stmt->get_result();

$rows = [];
$total = 0;
while ($r = $result->fetch_assoc()) {
    $r['id'] = (int)$r['id'];
    $r['amount'] = (float)$r['amount'];
    $total += $r['amount'];
    $rows[] = $r;
}

echo json_encode(["success" => 1, "total" => $total, "data" => $rows]);