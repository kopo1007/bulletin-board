<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%@ include file="header.jsp" %>
<%
    String keyStr = request.getParameter("key");
    if(keyStr == null || keyStr.isEmpty()){
        response.sendRedirect("gongji_list.jsp"); return;
    }
    int key = Integer.parseInt(keyStr);

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    String title="", content="";

    try {
        conn = getConn();
        ps = conn.prepareStatement("SELECT title,content FROM gongji WHERE id=?");
        ps.setInt(1, key);
        rs = ps.executeQuery();
        if(rs.next()){
            title   = rs.getString("title");
            content = rs.getString("content");
        }
    } catch(Exception e){
        out.println("<p style='color:red'>오류: "+e.getMessage()+"</p>");
    } finally {
        if(rs!=null) try{rs.close();}catch(Exception e){}
        if(ps!=null) try{ps.close();}catch(Exception e){}
        if(conn!=null) try{conn.close();}catch(Exception e){}
    }
%>
<h2>글 수정</h2>
<form method="post" action="gongji_write.jsp">
  <input type="hidden" name="key" value="<%=key%>">

  <div class="field-wrap">
    <label>제목</label>
    <input type="text" name="title" value="<%=title.replace("\"","&quot;")%>" maxlength="70" required>
  </div>
  <div class="field-wrap">
    <label>내용</label>
    <textarea name="content" style="min-height:180px" required><%=content%></textarea>
  </div>
  <div class="btn-row">
    <button type="submit" class="btn btn-primary">저장</button>
    <a href="gongji_view.jsp?key=<%=key%>" class="btn">취소</a>
    <a href="gongji_delete.jsp?key=<%=key%>" class="btn btn-danger"
       onclick="return confirm('정말 삭제할까요?')">삭제</a>
  </div>
</form>

<%@ include file="footer.jsp" %>
