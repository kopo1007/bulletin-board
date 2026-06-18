<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%
    String keyStr = request.getParameter("key");
    if(keyStr == null || keyStr.isEmpty()){
        response.sendRedirect("gongji_list.jsp"); return;
    }
    int key = Integer.parseInt(keyStr);

    Connection conn = null;
    PreparedStatement ps = null;

    try {
        conn = getConn();

        // 원글이면 댓글(같은 rootid)도 함께 삭제
        ps = conn.prepareStatement("SELECT rootid, relevel FROM gongji WHERE id=?");
        ps.setInt(1, key);
        ResultSet rs = ps.executeQuery();
        int rootid  = key;
        int relevel = 0;
        if(rs.next()){ rootid = rs.getInt("rootid"); relevel = rs.getInt("relevel"); }
        rs.close(); ps.close();

        if(relevel == 0){
            // 원글 삭제 → 같은 rootid 전부 삭제
            ps = conn.prepareStatement("DELETE FROM gongji WHERE rootid=?");
            ps.setInt(1, rootid);
        } else {
            // 댓글만 삭제
            ps = conn.prepareStatement("DELETE FROM gongji WHERE id=?");
            ps.setInt(1, key);
        }
        ps.executeUpdate();

    } catch(Exception e){
        out.println("오류: " + e.getMessage());
        return;
    } finally {
        if(ps != null) try{ ps.close(); }catch(Exception e){}
        if(conn != null) try{ conn.close(); }catch(Exception e){}
    }

    response.sendRedirect("gongji_list.jsp");
%>
