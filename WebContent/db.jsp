<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%!
    // ===== DB 연결 설정 =====
    // 본인 환경에 맞게 수정하세요
    static final String DB_URL  = "jdbc:mysql://10.0.2.2:3306/mydb?useSSL=false&serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
    static final String DB_USER = "root";
    static final String DB_PASS = "kopo07";

    Connection getConn() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    }
%>
