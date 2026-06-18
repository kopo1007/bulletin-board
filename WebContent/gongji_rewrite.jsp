<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    request.setCharacterEncoding("UTF-8");

    String title     = request.getParameter("title");
    String content   = request.getParameter("content");
    int    rootid    = Integer.parseInt(request.getParameter("rootid"));
    int    relevel   = Integer.parseInt(request.getParameter("relevel"));
    int    recnt     = Integer.parseInt(request.getParameter("recnt"));

    if(title == null || title.trim().isEmpty() || content == null || content.trim().isEmpty()){
        response.sendRedirect("gongji_list.jsp"); return;
    }

    Connection conn = null;
    PreparedStatement ps = null;

    try {
        conn = getConn();

        // ① 부모 recnt 보다 큰 같은 rootid 의 recnt 를 +1 (끼워넣기)
        ps = conn.prepareStatement(
            "UPDATE gongji SET recnt = recnt + 1 WHERE rootid = ? AND recnt > ?");
        ps.setInt(1, rootid);
        ps.setInt(2, recnt);
        ps.executeUpdate();
        ps.close();

        // ② 새 댓글 삽입  (relevel = 부모+1, recnt = 부모recnt+1)
        ps = conn.prepareStatement(
            "INSERT INTO gongji(title,date,content,rootid,relevel,recnt,viewcnt) VALUES(?,CURDATE(),?,?,?,?,0)");
        ps.setString(1, title.trim());
        ps.setString(2, content.trim());
        ps.setInt(3, rootid);
        ps.setInt(4, relevel + 1);
        ps.setInt(5, recnt + 1);
        ps.executeUpdate();

    } catch(Exception e){
        out.println("댓글 오류: " + e.getMessage());
        return;
    } finally {
        if(ps != null) try{ ps.close(); }catch(Exception e){}
        if(conn != null) try{ conn.close(); }catch(Exception e){}
    }

    response.sendRedirect("gongji_view.jsp?key=" + rootid);
%>
