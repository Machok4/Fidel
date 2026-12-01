\<?php
require "db.php";

$firstname = trim($_POST['firstname'] ?? '');
$email     = trim($_POST['email'] ?? '');
$password  = $_POST['password'] ?? '';
$confirm   = $_POST['confirmPassword'] ?? '';

if ($firstname === '' || $email === '' || $password === '') {
    echo json_encode(["success" => 0, "message" => "All fields are required"]);
    exit;
}
if ($password !== $confirm) {
    echo json_encode(["success" => 0, "message" => "Passwords do not match"]);
    exit;
}

$hash = password_hash($password, PASSWORD_DEFAULT);
$stmt = $conn->prepare("INSERT INTO users (firstname, email, password) VALUES (?, ?, ?)");
$stmt->bind_param("sss", $firstname, $email, $hash);

if ($stmt->execute()) {
    echo json_encode(["success" => 1, "message" => "Account created"]);
} else {
    echo json_encode(["success" => 0, "message" => "That email is already registered"]);
}