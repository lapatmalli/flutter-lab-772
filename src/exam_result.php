<?php
// Allowed origins to connect to this API include CRUD Method
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");
header("Content-Type: application/json; charset=UTF-8");

require('connect_db.php');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    // ตอบกลับ Preflight ของ CORS
    http_response_code(200);
    exit();
}

if ($_SERVER['REQUEST_METHOD'] === 'GET') {

    if(isset($_GET['course_code'])) {
        $course_code = mysqli_real_escape_string($conn, $_GET['course_code']);
        $sql = "SELECT * FROM exam_results WHERE course_code='$course_code'";
        
        $result = mysqli_query($conn, $sql);
        $exam_results = mysqli_fetch_all($result, MYSQLI_ASSOC);
        echo json_encode($exam_results);
    } elseif(isset($_GET['id'])) {
        $id = mysqli_real_escape_string($conn, $_GET['id']);
        $sql = "SELECT * FROM exam_results WHERE id='$id'";
    
        $result = mysqli_query($conn, $sql);
        $exam_results = mysqli_fetch_all($result, MYSQLI_ASSOC);
        echo json_encode($exam_results);
    } 
    // ?course_code=$courseCode&no_results=true"
     else {
        echo json_encode(["message" => "course_code is required"]);
        exit();
    }
}
elseif($_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    $student_code = mysqli_real_escape_string($conn, $data['student_code']);
    $course_code = mysqli_real_escape_string($conn, $data['course_code']);
    $point = mysqli_real_escape_string($conn, $data['point']);

    // Validation if fields are missing
    if (!isset($student_code) || !isset($course_code) || !isset($point)) {
        http_response_code(400);
        echo json_encode(["message" => "student_code, course_code, point are required"]);
        exit();
    }

    // Check existing student 
    $check_sql = "SELECT * FROM exam_results WHERE student_code='$student_code' AND course_code='$course_code'";
    $check_result = mysqli_query($conn, $check_sql);
    if (mysqli_num_rows($check_result) > 0) {
        http_response_code(409);
        echo json_encode(["message" => "Exam result for this student and course already exists"]);
        exit();
    }

    // convert point to integer
    $point = (int)$point;

    if (!is_numeric($point) || $point < 0 || $point > 100) {
        http_response_code(400);
        echo json_encode(["message" => "point must be a number between 0 and 100"]);
        exit();
    }
    // Insert new exam result
    $insert_sql = "INSERT INTO exam_results (student_code, course_code, point) VALUES ('$student_code', '$course_code', $point)";
    if(mysqli_query($conn, $insert_sql)) {
        //return with id of the new exam result
        $new_id = mysqli_insert_id($conn);
        http_response_code(201);
        echo json_encode(["message" => "Exam result created successfully", "id" => $new_id]);

    } else {
        http_response_code(500);
        echo json_encode(["message" => "Failed to create exam result"]);
        exit();
    }
}elseif ($_SERVER['REQUEST_METHOD'] === 'PUT') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    $id = mysqli_real_escape_string($conn, $_GET['id']);
    
    $point = mysqli_real_escape_string($conn, $data['point']);

    // Validation if fields are missing
    if (!isset($id) || !isset($point)) {
        http_response_code(400);
        echo json_encode(["message" => "id and point are required"]);
        exit();
    }

    // convert point to integer
    $point = (int)$point;

    if (!is_numeric($point) || $point < 0 || $point > 100) {
        http_response_code(400);
        echo json_encode(["message" => "point must be a number between 0 and 100"]);
        exit();
    }

    // Check existing exam result by id
    $check_sql = "SELECT * FROM exam_results WHERE id='$id'";
    $check_result = mysqli_query($conn, $check_sql);
    if (mysqli_num_rows($check_result) === 0) {
        http_response_code(404);
        echo json_encode(["message" => "Exam result not found"]);
        exit();
    }

    // Update exam result
    $update_sql = "UPDATE exam_results SET point=$point WHERE id='$id'";
    if (mysqli_query($conn, $update_sql)) {
        http_response_code(200);
        echo json_encode(["message" => "Exam result updated successfully"]);
    } else {
        http_response_code(500);
        echo json_encode(["message" => "Failed to update exam result"]);
        exit();
    }
}
elseif ($_SERVER['REQUEST_METHOD'] === 'DELETE') {
    if(!isset($_GET['id'])) {
        http_response_code(400);
        echo json_encode(["message" => "id is required"]);
        exit();
    }
    $id = mysqli_real_escape_string($conn, $_GET['id']);

    // Validation if id is missing
    if (!isset($id)) {
        http_response_code(400);
        echo json_encode(["message" => "id is required"]);
        exit();
    }

    $id = (int)$id;

    // Check existing exam result by id
    $check_sql = "SELECT * FROM exam_results WHERE id=$id";
    $check_result = mysqli_query($conn, $check_sql);
    if (mysqli_num_rows($check_result) === 0) {
        http_response_code(404);
        echo json_encode(["message" => "Exam result not found"]);
        exit();
    }

    // Delete exam result
    $delete_sql = "DELETE FROM exam_results WHERE id='$id'";
    if (mysqli_query($conn, $delete_sql)) {
        http_response_code(200);
        echo json_encode(["message" => "Exam result deleted successfully"]);
    } else {
        http_response_code(500);
        echo json_encode(["message" => "Failed to delete exam result"]);
        exit();
    }
} 
else {
    // Method Not Allowed
    http_response_code(405);
    echo json_encode(["message" => "Method Not Allowed"]);
    exit();
}




?>