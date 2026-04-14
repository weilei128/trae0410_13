package com.attendance.entity;

import java.io.Serializable;
import java.time.LocalDateTime;

public class AttendanceRecord implements Serializable {
    private String id;
    private String studentId;
    private String studentName;
    private String className;
    private LocalDateTime checkInTime;
    private String status;
    private String date;

    public AttendanceRecord() {}

    public AttendanceRecord(String id, String studentId, String studentName, 
                           String className, LocalDateTime checkInTime, String status, String date) {
        this.id = id;
        this.studentId = studentId;
        this.studentName = studentName;
        this.className = className;
        this.checkInTime = checkInTime;
        this.status = status;
        this.date = date;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getStudentId() {
        return studentId;
    }

    public void setStudentId(String studentId) {
        this.studentId = studentId;
    }

    public String getStudentName() {
        return studentName;
    }

    public void setStudentName(String studentName) {
        this.studentName = studentName;
    }

    public String getClassName() {
        return className;
    }

    public void setClassName(String className) {
        this.className = className;
    }

    public LocalDateTime getCheckInTime() {
        return checkInTime;
    }

    public void setCheckInTime(LocalDateTime checkInTime) {
        this.checkInTime = checkInTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getDate() {
        return date;
    }

    public void setDate(String date) {
        this.date = date;
    }
}
