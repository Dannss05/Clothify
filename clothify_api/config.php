<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
  http_response_code(200);
  exit;
}

mysqli_report(MYSQLI_REPORT_OFF);
$conn = new mysqli("localhost", "root", "", "clothify_db");
if ($conn->connect_error) {
  http_response_code(500);
  echo json_encode(["success" => false, "message" => "Koneksi database gagal"]);
  exit;
}
$conn->set_charset("utf8mb4");

function input() {
  $d = json_decode(file_get_contents("php://input"), true);
  return $d ?: $_POST;
}
function respond($arr, $code = 200) {
  http_response_code($code);
  echo json_encode($arr);
  exit;
}
