<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ include file="db.jsp" %>
<%@ include file="header.jsp" %>
<%
    // ===== 검색 / 페이지 파라미터 =====
    String keyword  = request.getParameter("keyword");
    if(keyword == null) keyword = "";
    String pageStr   = request.getParameter("page");
    int currentPage  = (pageStr != null && !pageStr.isEmpty()) ? Integer.parseInt(pageStr) : 1;
    int pageSize     = 10;
    
    Connection conn = null;
    PreparedStatement ps  = null;
    ResultSet rs = null;
    int totalCnt = 0;

    // 총 건수
    try {
        conn = getConn();
        String cntSql = "SELECT COUNT(*) FROM gongji WHERE title LIKE ?";
        ps = conn.prepareStatement(cntSql);
        ps.setString(1, "%" + keyword + "%");
        rs = ps.executeQuery();
        if(rs.next()) totalCnt = rs.getInt(1);
    } catch(Exception e) {
        out.println("<p style='color:red'>DB 오류: " + e.getMessage() + "</p>");
    } finally {
        if(rs != null) try{ rs.close(); }catch(Exception e){}
        if(ps != null) try{ ps.close(); }catch(Exception e){}
    }

    int totalPage = (int)Math.ceil((double)totalCnt / pageSize);
    if(totalPage < 1) totalPage = 1;
    if(currentPage > totalPage) currentPage = totalPage;
    int offset = (currentPage - 1) * pageSize;
%>
<h2>공지사항 게시판</h2>

<form method="get" action="gongji_list.jsp">
  <div class="search-row">
    <input type="text" name="keyword" value="<%=keyword%>" placeholder="제목 검색...">
    <button type="submit" class="btn">검색</button>
    <% if(!keyword.isEmpty()){ %>
    <a href="gongji_list.jsp" class="btn">전체 보기</a>
    <% } %>
  </div>
</form>

<div class="toolbar">
  <span style="font-size:12px;color:#888">전체 <%=totalCnt%>건</span>
  <a href="gongji_insert.jsp" class="btn btn-primary">새 글 쓰기</a>
</div>

<table>
  <thead>
    <tr>
      <th style="width:50px">번호</th>
      <th>제목</th>
      <th style="width:90px">등록일</th>
      <th style="width:50px">조회</th>
      <th style="width:40px">댓글</th>
    </tr>
  </thead>
  <tbody>
<%
    try {
        // rootid 내림차순 → 최신 원글 먼저, recnt 오름차순 → 댓글 순서
        String sql = "SELECT g.id, g.title, g.date, g.relevel, g.recnt, g.viewcnt, g.rootid, " +
                     "  (SELECT COUNT(*) FROM gongji r WHERE r.rootid = g.rootid AND r.relevel > 0) AS replyCnt " +
                     "FROM gongji g WHERE g.title LIKE ? " +
                     "ORDER BY g.rootid DESC, g.recnt ASC " +
                     "LIMIT ? OFFSET ?";
        ps = conn.prepareStatement(sql);
        ps.setString(1, "%" + keyword + "%");
        ps.setInt(2, pageSize);
        ps.setInt(3, offset);
        rs = ps.executeQuery();

        java.time.LocalDate now = java.time.LocalDate.now();
        boolean hasRow = false;
        while(rs.next()){
            hasRow = true;
            int    id       = rs.getInt("id");
            String title    = rs.getString("title");
            String dateStr  = rs.getString("date");
            int    relevel  = rs.getInt("relevel");
            int    viewcnt  = rs.getInt("viewcnt");
            int    replyCnt = rs.getInt("replyCnt");

            // New 배지: 오늘 기준 3일 이내
            boolean isNew = false;
            if(dateStr != null){
                java.time.LocalDate d = java.time.LocalDate.parse(dateStr);
                isNew = !d.isBefore(now.minusDays(3));
            }

            // 댓글 들여쓰기 화살표
            String indent = "";
            String arrow  = "";
            for(int i=0;i<relevel;i++){ indent += "&nbsp;&nbsp;&nbsp;&nbsp;"; arrow += "↳"; }
%>
    <tr>
      <td class="cnt"><%=id%></td>
      <td class="td-title">
        <%=indent%>
        <% if(relevel>0){ %><span class="badge-re"><%=arrow%></span><% } %>
        <a class="list-title" href="gongji_view.jsp?key=<%=id%>"><%=title%></a>
        <% if(isNew){ %><span class="badge-new">N</span><% } %>
        <% if(relevel==0 && replyCnt>0){ %><span style="font-size:11px;color:#1a5fa8;">&nbsp;[<%=replyCnt%>]</span><% } %>
      </td>
      <td class="cnt"><%=dateStr%></td>
      <td class="cnt"><%=viewcnt%></td>
      <td class="cnt"><%=replyCnt > 0 ? String.valueOf(replyCnt) : "-"%></td>
    </tr>
<%
        }
        if(!hasRow){
            out.println("<tr><td colspan='5' class='no-data'>등록된 게시물이 없습니다.</td></tr>");
        }
    } catch(Exception e) {
        out.println("<tr><td colspan='5' style='color:red'>오류: " + e.getMessage() + "</td></tr>");
    } finally {
        if(rs != null) try{ rs.close(); }catch(Exception e){}
        if(ps != null) try{ ps.close(); }catch(Exception e){}
        if(conn != null) try{ conn.close(); }catch(Exception e){}
    }
%>
  </tbody>
</table>

<!-- 페이지네이션 -->
<div class="pager">
<%
    int blockSize = 5;
    int startPage = ((currentPage-1)/blockSize)*blockSize + 1;
    int endPage   = Math.min(startPage + blockSize - 1, totalPage);
    if(startPage > 1)
        out.println("<a href='gongji_list.jsp?page="+(startPage-1)+"&keyword="+keyword+"'>이전</a>");
    for(int i = startPage; i <= endPage; i++){
        if(i == currentPage)
            out.println("<span class='cur'>"+i+"</span>");
        else
            out.println("<a href='gongji_list.jsp?page="+i+"&keyword="+keyword+"'>"+i+"</a>");
    }
    if(endPage < totalPage)
        out.println("<a href='gongji_list.jsp?page="+(endPage+1)+"&keyword="+keyword+"'>다음</a>");
%>
</div>

<%@ include file="footer.jsp" %>
