package com.attendance.service;

import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONArray;
import com.alibaba.fastjson.JSONObject;
import com.attendance.constant.AttendanceStatus;
import com.attendance.entity.AttendanceRecord;
import com.attendance.entity.Student;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.annotation.PostConstruct;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class AttendanceService {
    
    @Value("${attendance.data-file}")
    private String dataFilePath;
    
    @Value("${attendance.late-threshold}")
    private String lateThreshold;
    
    private List<Student> students = new ArrayList<>();
    private List<AttendanceRecord> records = new ArrayList<>();
    
    @PostConstruct
    public void init() {
        initDataFile();
        loadData();
        initDefaultStudents();
    }
    
    private void initDataFile() {
        try {
            Path path = Paths.get(dataFilePath);
            if (!Files.exists(path.getParent())) {
                Files.createDirectories(path.getParent());
            }
            if (!Files.exists(path)) {
                JSONObject initialData = new JSONObject();
                initialData.put("students", new JSONArray());
                initialData.put("records", new JSONArray());
                Files.write(path, initialData.toJSONString().getBytes());
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
    
    private void loadData() {
        try {
            Path path = Paths.get(dataFilePath);
            if (Files.exists(path)) {
                String content = new String(Files.readAllBytes(path));
                JSONObject data = JSON.parseObject(content);
                
                JSONArray studentArray = data.getJSONArray("students");
                if (studentArray != null) {
                    students = studentArray.toJavaList(Student.class);
                }
                
                JSONArray recordArray = data.getJSONArray("records");
                if (recordArray != null) {
                    records = recordArray.toJavaList(AttendanceRecord.class);
                }
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
    
    private void saveData() {
        try {
            JSONObject data = new JSONObject();
            data.put("students", students);
            data.put("records", records);
            Files.write(Paths.get(dataFilePath), data.toJSONString().getBytes());
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
    
    private void initDefaultStudents() {
        if (students.isEmpty()) {
            students.add(new Student("S001", "张三", "计算机1班"));
            students.add(new Student("S002", "李四", "计算机1班"));
            students.add(new Student("S003", "王五", "计算机1班"));
            students.add(new Student("S004", "赵六", "计算机1班"));
            students.add(new Student("S005", "钱七", "计算机1班"));
            saveData();
        }
    }
    
    public List<Student> getAllStudents() {
        return students;
    }
    
    public synchronized AttendanceRecord checkIn(String studentId) {
        Student student = students.stream()
                .filter(s -> s.getStudentId().equals(studentId))
                .findFirst()
                .orElse(null);
        
        if (student == null) {
            throw new RuntimeException("学生不存在: " + studentId);
        }
        
        LocalDateTime now = LocalDateTime.now();
        String today = now.format(DateTimeFormatter.ofPattern("yyyy-MM-dd"));
        
        boolean alreadyCheckedIn = records.stream()
                .anyMatch(r -> r.getStudentId().equals(studentId) && r.getDate().equals(today));
        
        if (alreadyCheckedIn) {
            throw new RuntimeException("今日已打卡，请勿重复打卡");
        }
        
        LocalTime currentTime = now.toLocalTime();
        LocalTime lateTime = LocalTime.parse(lateThreshold);
        String status = currentTime.isAfter(lateTime) ? AttendanceStatus.LATE : AttendanceStatus.NORMAL;
        
        AttendanceRecord record = new AttendanceRecord(
                UUID.randomUUID().toString(),
                studentId,
                student.getStudentName(),
                student.getClassName(),
                now,
                status,
                today
        );
        
        records.add(record);
        saveData();
        
        return record;
    }
    
    public List<AttendanceRecord> getRecordsByDate(String date) {
        return records.stream()
                .filter(r -> r.getDate().equals(date))
                .collect(Collectors.toList());
    }
    
    public List<AttendanceRecord> getRecordsByStudentId(String studentId) {
        return records.stream()
                .filter(r -> r.getStudentId().equals(studentId))
                .collect(Collectors.toList());
    }
    
    public List<AttendanceRecord> getAllRecords() {
        return records;
    }
    
    public JSONObject getStatistics(String studentId, String startDate, String endDate) {
        List<AttendanceRecord> filteredRecords = records.stream()
                .filter(r -> studentId == null || studentId.isEmpty() || r.getStudentId().equals(studentId))
                .filter(r -> startDate == null || startDate.isEmpty() || r.getDate().compareTo(startDate) >= 0)
                .filter(r -> endDate == null || endDate.isEmpty() || r.getDate().compareTo(endDate) <= 0)
                .collect(Collectors.toList());
        
        long totalDays = filteredRecords.stream()
                .map(AttendanceRecord::getDate)
                .distinct()
                .count();
        
        long normalCount = filteredRecords.stream()
                .filter(r -> AttendanceStatus.NORMAL.equals(r.getStatus()))
                .count();
        
        long lateCount = filteredRecords.stream()
                .filter(r -> AttendanceStatus.LATE.equals(r.getStatus()))
                .count();
        
        JSONObject stats = new JSONObject();
        stats.put("totalDays", totalDays);
        stats.put("normalCount", normalCount);
        stats.put("lateCount", lateCount);
        stats.put("attendanceRate", totalDays > 0 ? 
                String.format("%.2f%%", (normalCount + lateCount) * 100.0 / totalDays) : "0.00%");
        
        return stats;
    }
    
    public Student getStudentById(String studentId) {
        return students.stream()
                .filter(s -> s.getStudentId().equals(studentId))
                .findFirst()
                .orElse(null);
    }
    
    public void addStudent(Student student) {
        boolean exists = students.stream()
                .anyMatch(s -> s.getStudentId().equals(student.getStudentId()));
        if (exists) {
            throw new RuntimeException("学号已存在: " + student.getStudentId());
        }
        students.add(student);
        saveData();
    }
}
