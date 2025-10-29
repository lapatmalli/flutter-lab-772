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

    if(isset($_GET['course_code'])) {
        $course_code = mysqli_real_escape_string($conn, $_GET['course_code']);
        $sql = "SELECT * FROM courses WHERE course_code='$course_code'";
        $result = mysqli_query($conn, $sql);
        $course = mysqli_fetch_assoc($result);
        if($course) {
            echo json_encode($course);
        } else {
            http_response_code(404);
            echo json_encode(["message" => "Course not found"]);
            exit();
        } 

    } elseif(!isset($_GET['course_code'])) {
        $sql = "SELECT * FROM courses";
        $result = mysqli_query($conn, $sql);
        $courses = mysqli_fetch_all($result, MYSQLI_ASSOC);
        echo json_encode($courses);
    }else {
        http_response_code(400);
        echo json_encode(["message" => "Bad Request"]);
        exit();
    }
}

// Post(create) a new student
elseif ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    $course_code = mysqli_real_escape_string($conn, $data['course_code']);
    $course_name = mysqli_real_escape_string($conn, $data['course_name']);
    $credit = mysqli_real_escape_string($conn, $data['credit']);

    // Validation if fields are missing
    if (!isset($course_code) || !isset($course_name) || !isset($credit)) {
        http_response_code(400);
        echo json_encode(["message" => "course_code, course_name, and credit are required"]);
        exit();
    }

    if (strlen($course_code) > 8) {
        http_response_code(400);
        echo json_encode(["message" => "course_code must not exceed 8 characters"]);
        exit();
    }

    // Check existing course_code
    $check_sql = "SELECT * FROM courses WHERE course_code='$course_code'";
    $check_result = mysqli_query($conn, $check_sql);
    if(mysqli_num_rows($check_result) > 0) {
        http_response_code(409);
        echo json_encode(["message" => "Course with this course_code already exists"]);
        exit();
    }
    // Check existing course_name
    $check_sql = "SELECT * FROM courses WHERE course_name='$course_name'";
    $check_result = mysqli_query($conn, $check_sql);
    if(mysqli_num_rows($check_result) > 0) {
        http_response_code(409);
        echo json_encode(["message" => "Course with this course_name already exists"]);
        exit();
    }

    // Parse credit to integer
    $credit = (int)$credit;
    if($credit <= 0) {
        http_response_code(400);
        echo json_encode(["message" => "credit must be a positive integer"]);
        exit();
    }

    $sql = "INSERT INTO courses (course_code, course_name, credit) VALUES ('$course_code', '$course_name', $credit)";

    if (mysqli_query($conn, $sql)) {
        http_response_code(201);
        echo json_encode(["message" => "Course created successfully"]);
    } else {
        http_response_code(500);
        echo json_encode(["message" => "Error creating course: " . mysqli_error($conn)]);
    }

}

else if ($_SERVER['REQUEST_METHOD'] === 'PUT') {
    $data = json_decode(file_get_contents("php://input"), true);
    $edit_course_code  = mysqli_real_escape_string($conn, $data['edit_course_code']); 
    $current_course_code = mysqli_real_escape_string($conn, $data['current_course_code']);

    $edit_course_name = mysqli_real_escape_string($conn, $data['edit_course_name']);
    $current_course_name = mysqli_real_escape_string($conn, $data['current_course_name']);

    $credit = mysqli_real_escape_string($conn, $data['credit']);

    // // Validation All fields are required   
    // if (!isset($edit_course_code) || !isset($edit_course_code) || !isset($current_course_name) || !isset($credit) || !isset($edit_course_name)) {
    //     http_response_code(400);
    //     echo json_encode(["message" => "current_course_code, edit_course_code, course_name, credit are required"]);
    //     exit();
    // }

    // if (strlen($edit_course_code) > 8) {
    //     http_response_code(400);
    //     echo json_encode(["message" => "course_code must not exceed 8 characters"]);
    //     exit();
    // }
    // if (strlen($edit_course_name) < 6) {
    //     http_response_code(400);
    //     echo json_encode(["message" => "course_name must be at least 6 characters"]);
    //     exit();
    // }

    // Check existing course_code
    $check_sql = "SELECT * FROM courses WHERE course_code='$edit_course_code' AND course_code != '$current_course_code'";
    $check_result = mysqli_query($conn, $check_sql);
    if(mysqli_num_rows($check_result) > 0) {
        http_response_code(409);
        echo json_encode(["message" => "Course with this course_code already exists"]);
        exit();
    }
    // Check existing course_name
    $check_sql = "SELECT * FROM courses WHERE course_name='$edit_course_name' AND course_name != '$current_course_name'";
    $check_result = mysqli_query($conn, $check_sql);
    if(mysqli_num_rows($check_result) > 0) {
        http_response_code(409);
        echo json_encode(["message" => "Course with this course_name already exists"]);
        exit();
    }

    // Parse credit to integer
    $credit = (int)$credit;
    if($credit <= 0) {
        http_response_code(400);
        echo json_encode(["message" => "credit must be a positive integer"]);
        exit();
    }

    // Update course
    $sql = "UPDATE courses SET course_code='$edit_course_code', course_name='$edit_course_name', credit=$credit WHERE course_code='$current_course_code'";

    if (mysqli_query($conn, $sql)) {
        http_response_code(200);
        echo json_encode(["message" => "Course updated successfully"]);
    } else {
        http_response_code(500);
        echo json_encode(["message" => "Error updating course: " . mysqli_error($conn)]);
    }

}

// Delete a course by course_code       
elseif ($_SERVER['REQUEST_METHOD'] === 'DELETE') {
    if(isset($_GET['course_code'])) {
        $course_code = mysqli_real_escape_string($conn, $_GET['course_code']);
        $sql = "DELETE FROM courses WHERE course_code='$course_code'";
        if (mysqli_query($conn, $sql)) {
            http_response_code(204);
            echo json_encode(["message" => "Course deleted successfully"]);
        } else {
            http_response_code(500);
            echo json_encode(["message" => "Error deleting course: " . mysqli_error($conn)]);
        }
    } else {
        http_response_code(400);
        echo json_encode(["message" => "course_code is required for deletion"]);
        exit();
    }
} else {
    http_response_code(405);
    echo json_encode(["message" => "Method Not Allowed"]);
    exit();
}
?>