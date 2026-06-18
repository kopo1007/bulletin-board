<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    request.setCharacterEncoding("UTF-8");

    String keyStr  = request.getParameter("key");
    String title   = request.getParameter("title");
    String content = request.getParameter("content");

    if(title == null || title.trim().isEmpty() || content == null || content.trim().isEmpty()){
        response.sendRedirect("gongji_list.jsp"); return;
    }

    Connection conn = null;
    PreparedStatement ps = null;

    try {
        conn = getConn();

        if("INSERT".equals(keyStr)){
            // 신규 등록: rootid는 INSERT 후 생성된 id로 업데이트
            ps = conn.prepareStatement(
                "INSERT INTO gongji(title,date,content,rootid,relevel,recnt,viewcnt) VALUES(?,CURDATE(),?,0,0,0,0)",
                Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, title.trim());
            ps.setString(2, content.trim());
            ps.executeUpdate();
            ResultSet rs = ps.getGeneratedKeys();
            if(rs.next()){
                int newId = rs.getInt(1);
                PreparedStatement ps2 = conn.prepareStatement("UPDATE gongji SET rootid=? WHERE id=?");
                ps2.setInt(1, newId);
                ps2.setInt(2, newId);
                ps2.executeUpdate();
                ps2.close();
            }
            rs.close();
        } else {
            // 수정
            int key = Integer.parseInt(keyStr);
            ps = conn.prepareStatement("UPDATE gongji SET title=?, content=? WHERE id=?");
            ps.setString(1, title.trim());
            ps.setString(2, content.trim());
            ps.setInt(3, key);
            ps.executeUpdate();
        }
    } catch(Exception e){
        out.println("오류: " + e.getMessage());
        return;
    } finally {
        if(ps != null) try{ ps.close(); }catch(Exception e){}
        if(conn != null) try{ conn.close(); }catch(Exception e){}
    }

    response.sendRedirect("gongji_list.jsp");
%>
