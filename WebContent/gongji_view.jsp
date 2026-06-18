<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="db.jsp" %>
<%@ include file="header.jsp" %>
<%
    String keyStr = request.getParameter("key");
    if(keyStr == null || keyStr.isEmpty()){
        response.sendRedirect("gongji_list.jsp");
        return;
    }
    int key = Integer.parseInt(keyStr);

    Connection conn  = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    String title="", dateStr="", content="";
    int viewcnt=0, rootid=0, relevel=0, recnt=0;

    try {
        conn = getConn();

        // 조회수 증가
        ps = conn.prepareStatement("UPDATE gongji SET viewcnt = viewcnt+1 WHERE id=?");
        ps.setInt(1, key);
        ps.executeUpdate();
        ps.close();

        // 글 조회
        ps = conn.prepareStatement("SELECT id,title,date,content,viewcnt,rootid,relevel,recnt FROM gongji WHERE id=?");
        ps.setInt(1, key);
        rs = ps.executeQuery();
        if(!rs.next()){
            out.println("<p>존재하지 않는 게시글입니다.</p>");
%>
            <a href="gongji_list.jsp" class="btn">목록</a>
<%
            rs.close(); ps.close(); conn.close();
%>
<%@ include file="footer.jsp" %>
<%
            return;
        }
        title   = rs.getString("title");
        dateStr = rs.getString("date");
        content = rs.getString("content");
        viewcnt = rs.getInt("viewcnt");
        rootid  = rs.getInt("rootid");
        relevel = rs.getInt("relevel");
        recnt   = rs.getInt("recnt");
        rs.close(); ps.close();
%>

<h2><%=title%></h2>
<div class="info-row">
  <span>등록일: <strong><%=dateStr%></strong></span>
  <span>조회수: <strong><%=viewcnt%></strong></span>
  <span>글번호: <strong><%=key%></strong></span>
  <span>댓글레벨: <%=relevel%> / 원글: <%=rootid%> / 순서: <%=recnt%></span>
</div>
<div class="view-content"><%=content.replace("<","&lt;").replace(">","&gt;")%></div>

<div class="btn-row">
  <a href="gongji_list.jsp" class="btn">목록</a>
  <a href="gongji_update.jsp?key=<%=key%>" class="btn">수정</a>
  <a href="gongji_delete.jsp?key=<%=key%>" class="btn btn-danger"
     onclick="return confirm('정말 삭제할까요?')">삭제</a>
  <a href="gongji_reinsert.jsp?key=<%=key%>&rootid=<%=rootid%>&relevel=<%=relevel%>&recnt=<%=recnt%>"
     class="btn btn-primary">댓글 달기</a>
</div>

<!-- ===== 댓글 목록 ===== -->
<p class="section-title">댓글</p>
<div id="comment-list">
<%
        // 댓글 목록 (같은 원글(rootid), 원글 제외, recnt 순서)
        ps = conn.prepareStatement(
            "SELECT id,title,content,date,relevel,recnt FROM gongji " +
            "WHERE rootid=? AND relevel>0 ORDER BY recnt ASC");
        ps.setInt(1, rootid);
        rs = ps.executeQuery();
        boolean hasCmt = false;
        while(rs.next()){
            hasCmt = true;
            int    cid      = rs.getInt("id");
            String ctitle   = rs.getString("title");
            String ccontent = rs.getString("content");
            String cdate    = rs.getString("date");
            int    clevel   = rs.getInt("relevel");

            String indentClass = clevel == 1 ? "re-indent1" : (clevel >= 2 ? "re-indent2" : "");
            String arrows = "";
            for(int i=0;i<clevel;i++) arrows += "↳";
%>
  <div class="comment <%=indentClass%>">
    <div class="comment-header">
      <span><span class="badge-re"><%=arrows%></span><%=ctitle%> &middot; <%=cdate%></span>
      <a href="gongji_reinsert.jsp?key=<%=cid%>&rootid=<%=rootid%>&relevel=<%=clevel%>&recnt=<%=rs.getInt("recnt")%>"
         class="btn btn-sm">답글</a>
    </div>
    <div class="comment-body"><%=ccontent.replace("<","&lt;").replace(">","&gt;")%></div>
  </div>
<%
        }
        if(!hasCmt) out.println("<p class='no-data' style='padding:12px 0'>아직 댓글이 없어요.</p>");
        rs.close(); ps.close();
    } catch(Exception e) {
        out.println("<p style='color:red'>오류: " + e.getMessage() + "</p>");
    } finally {
        if(conn != null) try{ conn.close(); }catch(Exception e){}
    }
%>
</div>

<%@ include file="footer.jsp" %>
