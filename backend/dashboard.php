<?php
require "db.php";

$user_id = (int)($_GET['user_id'] ?? 0);

function one($conn, $sql, $user_id) {
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("i", $user_id);
    $stmt->execute();
    $row = $stmt->get_result()->fetch_row();
    return (float)($row[0] ?? 0);
}

$balance = one($conn, "SELECT balance FROM users WHERE id = ?", $user_id);
$spent   = one($conn, "SELECT COALESCE(SUM(amount),0) FROM expenses WHERE user_id = ?", $user_id);
$saved   = one($conn, "SELECT COALESCE(SUM(amount),0) FROM savings WHERE user_id = ?", $user_id);

echo json_encode([
    "success" => 1,
    "data" => [
        "total"     => $balance,
        "available" => $balance - $spent - $saved,
        "spent"     => $spent,
        "saved"     => $saved
    ]
]);