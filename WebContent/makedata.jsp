<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="db.jsp" %>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>DB 초기화</title></head>
<body>
<h2>DB 초기화 / 테이블 생성</h2>
<%
    Connection conn = null;
    Statement  stmt = null;
    try {
        conn = getConn();
        stmt = conn.createStatement();

        // 테이블 생성 (없으면 생성)
        String sql1 = "CREATE TABLE IF NOT EXISTS gongji (" +
            "id       INT NOT NULL PRIMARY KEY AUTO_INCREMENT, " +
            "title    VARCHAR(70), " +
            "date     DATE, " +
            "content  TEXT, " +
            "rootid   INT, " +
            "relevel  INT DEFAULT 0, " +
            "recnt    INT DEFAULT 0, " +
            "viewcnt  INT DEFAULT 0" +
            ") DEFAULT CHARSET=utf8mb4";
        stmt.executeUpdate(sql1);
        out.println("<p>✅ gongji 테이블 생성(또는 이미 존재)</p>");

        // 샘플 데이터 삽입
        stmt.executeUpdate("DELETE FROM gongji");

        String ins = "INSERT INTO gongji(title,date,content,rootid,relevel,recnt,viewcnt) VALUES(?,CURDATE(),?,?,0,0,0)";
        PreparedStatement ps = conn.prepareStatement(ins, Statement.RETURN_GENERATED_KEYS);

        // 샘플 원글 1
        ps.setString(1, "1월 신규 공지사항");
        ps.setString(2, "새해 첫 공지사항입니다.\n올 한 해도 잘 부탁드립니다!");
        ps.setInt(3, 0);
        ps.executeUpdate();
        ResultSet rs = ps.getGeneratedKeys();
        int id1 = rs.next() ? rs.getInt(1) : 1;
        conn.createStatement().executeUpdate("UPDATE gongji SET rootid="+id1+" WHERE id="+id1);

        // 샘플 원글 2
        ps.setString(1, "2월 공지 - 시스템 점검");
        ps.setString(2, "2월 20일 오후 11시~새벽 2시 정기 점검입니다.\n서비스 이용이 일시 중단됩니다.");
        ps.setInt(3, 0);
        ps.executeUpdate();
        rs = ps.getGeneratedKeys();
        int id2 = rs.next() ? rs.getInt(1) : 2;
        conn.createStatement().executeUpdate("UPDATE gongji SET rootid="+id2+" WHERE id="+id2);

        // 원글 1 의 댓글
        PreparedStatement ps2 = conn.prepareStatement(
            "INSERT INTO gongji(title,date,content,rootid,relevel,recnt,viewcnt) VALUES(?,CURDATE(),?,?,1,1,0)");
        ps2.setString(1, "re: 1월 신규 공지사항");
        ps2.setString(2, "새해 복 많이 받으세요!");
        ps2.setInt(3, id1);
        ps2.executeUpdate();

        ps.close(); ps2.close();
        out.println("<p>✅ 샘플 데이터 삽입 완료</p>");
        out.println("<p><a href='gongji_list.jsp'>게시판으로 이동 →</a></p>");

    } catch(Exception e) {
        out.println("<p style='color:red'>❌ 오류: " + e.getMessage() + "</p>");
        e.printStackTrace();
    } finally {
        if(stmt != null) try{ stmt.close(); }catch(Exception e){}
        if(conn != null) try{ conn.close(); }catch(Exception e){}
    }
%>
</body>
</html>
