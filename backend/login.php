<?php
require "db.php";

$email    = trim($_POST['username'] ?? '');
$password = $_POST['password'] ?? '';

$stmt = $conn->prepare("SELECT id, firstname, email, password, balance FROM users WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();
$row = $stmt->get_result()->fetch_assoc();

if ($row && password_verify($password, $row['password'])) {
    echo json_encode([
        "success"   => 1,
        "message"   => "Login successful",
        "id"        => (int)$row['id'],
        "firstname" => $row['firstname'],
        "email"     => $row['email'],
        "balance"   => $row['balance']
    ]);
} else {
    echo json_encode(["success" => 0, "message" => "Invalid username or password"]);
}