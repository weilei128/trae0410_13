package com.attendance.controller;

import com.alibaba.fastjson.JSONObject;
import com.attendance.common.Result;
import com.attendance.entity.AttendanceRecord;
import com.attendance.entity.Student;
import com.attendance.service.AttendanceService;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletResponse;
import java.io.ByteArrayOutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.format.DateTimeFormatter;
import java.util.List;

@RestController
@RequestMapping("/api/attendance")
@CrossOrigin(origins = "*")
public class AttendanceController {
    
    private final AttendanceService attendanceService;
    
    public AttendanceController(AttendanceService attendanceService) {
        this.attendanceService = attendanceService;
    }
    
    @GetMapping("/students")
    public Result<List<Student>> getAllStudents() {
        return Result.success(attendanceService.getAllStudents());
    }
    
    @PostMapping("/students")
    public Result<Student> addStudent(@RequestBody Student student) {
        attendanceService.addStudent(student);
        return Result.success("添加成功", student);
    }
    
    @PostMapping("/check-in")
    public Result<AttendanceRecord> checkIn(@RequestBody JSONObject request) {
        String studentId = request.getString("studentId");
        if (studentId == null || studentId.trim().isEmpty()) {
            return Result.error(400, "学号不能为空");
        }
        AttendanceRecord record = attendanceService.checkIn(studentId);
        return Result.success("打卡成功", record);
    }
    
    @GetMapping("/records")
    public Result<List<AttendanceRecord>> getRecords(
            @RequestParam(required = false) String date,
            @RequestParam(required = false) String studentId) {
        if (date != null && !date.isEmpty()) {
            return Result.success(attendanceService.getRecordsByDate(date));
        }
        if (studentId != null && !studentId.isEmpty()) {
            return Result.success(attendanceService.getRecordsByStudentId(studentId));
        }
        return Result.success(attendanceService.getAllRecords());
    }
    
    @GetMapping("/statistics")
    public Result<JSONObject> getStatistics(
            @RequestParam(required = false) String studentId,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        return Result.success(attendanceService.getStatistics(studentId, startDate, endDate));
    }
    
    @GetMapping("/export")
    public void exportRecords(
            @RequestParam(required = false) String date,
            @RequestParam(required = false) String studentId,
            HttpServletResponse response) throws Exception {
        
        List<AttendanceRecord> records;
        if (date != null && !date.isEmpty()) {
            records = attendanceService.getRecordsByDate(date);
        } else if (studentId != null && !studentId.isEmpty()) {
            records = attendanceService.getRecordsByStudentId(studentId);
        } else {
            records = attendanceService.getAllRecords();
        }
        
        Workbook workbook = new XSSFWorkbook();
        Sheet sheet = workbook.createSheet("考勤记录");
        
        Row headerRow = sheet.createRow(0);
        headerRow.createCell(0).setCellValue("序号");
        headerRow.createCell(1).setCellValue("学号");
        headerRow.createCell(2).setCellValue("姓名");
        headerRow.createCell(3).setCellValue("班级");
        headerRow.createCell(4).setCellValue("打卡日期");
        headerRow.createCell(5).setCellValue("打卡时间");
        headerRow.createCell(6).setCellValue("状态");
        
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
        for (int i = 0; i < records.size(); i++) {
            AttendanceRecord record = records.get(i);
            Row row = sheet.createRow(i + 1);
            row.createCell(0).setCellValue(i + 1);
            row.createCell(1).setCellValue(record.getStudentId());
            row.createCell(2).setCellValue(record.getStudentName());
            row.createCell(3).setCellValue(record.getClassName());
            row.createCell(4).setCellValue(record.getDate());
            row.createCell(5).setCellValue(record.getCheckInTime().format(formatter));
            row.createCell(6).setCellValue(record.getStatus());
        }
        
        for (int i = 0; i < 7; i++) {
            sheet.autoSizeColumn(i);
        }
        
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        String fileName = URLEncoder.encode("考勤记录.xlsx", StandardCharsets.UTF_8.toString());
        response.setHeader("Content-Disposition", "attachment;filename=" + fileName);
        
        workbook.write(response.getOutputStream());
        workbook.close();
    }
    
    @GetMapping("/students/{studentId}")
    public Result<Student> getStudentById(@PathVariable String studentId) {
        Student student = attendanceService.getStudentById(studentId);
        if (student == null) {
            return Result.error(404, "学生不存在");
        }
        return Result.success(student);
    }
}
