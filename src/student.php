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

// Get all students if no student_code is provided or get a specific student by student_code
if ($_SERVER['REQUEST_METHOD'] === 'GET') {

    if(isset($_GET['student_code'])) {
        $student_code = mysqli_real_escape_string($conn, $_GET['student_code']);
        $sql = "SELECT * FROM students WHERE student_code='$student_code'";
        $result = mysqli_query($conn, $sql);
        $student = mysqli_fetch_assoc($result);
        if($student) {
            echo json_encode($student);
        } else {
            http_response_code(404);
            echo json_encode(["message" => "Student not found"]);
            exit();
        } 
        
    } elseif(!isset($_GET['student_code'])) {
        $sql = "SELECT * FROM students";
        $result = mysqli_query($conn, $sql);
        $students = mysqli_fetch_all($result, MYSQLI_ASSOC);
        echo json_encode($students);

    // get student who not have exam result
    } elseif(isset($_GET['no_exam_result'])) {
        $sql = "SELECT * FROM students WHERE student_code NOT IN (SELECT DISTINCT student_code FROM exam_results)";
        $result = mysqli_query($conn, $sql);
        $students = mysqli_fetch_all($result, MYSQLI_ASSOC);
        echo json_encode($students);
    
    }else {
        http_response_code(400);
        echo json_encode(["message" => "Bad Request"]);
        exit();
    }
}

// Post(create) a new student
elseif ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    $student_code = mysqli_real_escape_string($conn, $data['student_code']);
    $student_name = mysqli_real_escape_string($conn, $data['student_name']);
    $gender = mysqli_real_escape_string($conn, $data['gender']);

    // Validation if fields are missing
    if (!isset($student_code) || !isset($student_name) || !isset($gender)) {
        http_response_code(400);
        echo json_encode(["message" => "student_code, student_name, and gender are required"]); 
        exit();
    }

    // Check existing student 
    $check_sql = "SELECT * FROM students WHERE student_code='$student_code'";
    $check_result = mysqli_query($conn, $check_sql);
    if(mysqli_num_rows($check_result) > 0) {
        http_response_code(409);
        echo json_encode(["message" => "Student with this student_code already exists"]);
        exit();
    }
    // Uppercase gender then validate
    $gender = strtoupper($gender);
    if($gender !== 'M' && $gender !== 'F') {
        http_response_code(400);
        echo json_encode(["message" => "Invalid gender. Gender must be 'M' or 'F'"]);
        exit();
    }

    $sql = "INSERT INTO students (student_code, student_name, gender) VALUES ('$student_code', '$student_name', '$gender')";

    if (mysqli_query($conn, $sql)) {
        http_response_code(201);
        echo json_encode(["message" => "Student created successfully"]);
    } else {
        http_response_code(500);
        echo json_encode(["message" => "Error creating student: " . mysqli_error($conn)]);
    }

}

// Update a student by student_code
else if ($_SERVER['REQUEST_METHOD'] === 'PUT') {
    $data = json_decode(file_get_contents("php://input"), true);
    $current_student_code = mysqli_real_escape_string($conn, $data['current_student_code']);
    $edit_student_code  = mysqli_real_escape_string($conn, $data['edit_student_code']);  
    $student_name = mysqli_real_escape_string($conn, $data['student_name']);
    $gender = mysqli_real_escape_string($conn, $data['gender']);

    // Validation if fields are missing
    if (!isset($current_student_code) || !isset($edit_student_code) || !isset($student_name) || !isset($gender)) {
        http_response_code(400);
        echo json_encode(["message" => "current_student_code, edit_student_code, student_name, gender are required"]);
        exit();
    }

    $check_sql = "SELECT * FROM students WHERE student_code='$edit_student_code' AND student_code != '$current_student_code'";
    $check_result = mysqli_query($conn, $check_sql);

    if(mysqli_num_rows($check_result) > 0) {
        http_response_code(409);
        echo json_encode(["message" => "Student with this student_code already exists"]);
        exit();
    }

    $sql = "UPDATE students SET student_code='$edit_student_code', student_name='$student_name', gender='$gender' WHERE student_code='$current_student_code'";
    
    if (mysqli_query($conn, $sql)) {
        http_response_code(200);
        echo json_encode(["message" => "Student updated successfully"]);
    } else {
        http_response_code(500);
        echo json_encode(["message" => "Error updating student: " . mysqli_error($conn)]);
    }

}

// Delete a student by student_code
elseif ($_SERVER['REQUEST_METHOD'] === 'DELETE') {
    if(isset($_GET['student_code'])) {
        $student_code = mysqli_real_escape_string($conn, $_GET['student_code']);
        $sql = "DELETE FROM students WHERE student_code='$student_code'";
        if (mysqli_query($conn, $sql)) {
            http_response_code(204);
            echo json_encode(["message" => "Student deleted successfully"]);
        } else {
            http_response_code(500);
            echo json_encode(["message" => "Error deleting student: " . mysqli_error($conn)]);
        }
    } else {
        http_response_code(400);
        echo json_encode(["message" => "student_code is required for deletion"]);
        exit();
    }
} else {
    http_response_code(405);
    echo json_encode(["message" => "Method Not Allowed"]);
    exit();
}
?>