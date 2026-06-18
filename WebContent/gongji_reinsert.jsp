<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>
<%
    // 부모 글 정보 전달
    String parentKey    = request.getParameter("key");     // 부모 글 id
    String rootidStr    = request.getParameter("rootid");  // 원글 rootid
    String relevelStr   = request.getParameter("relevel"); // 부모의 relevel
    String recntStr     = request.getParameter("recnt");   // 부모의 recnt

    int rootid  = (rootidStr  != null && !rootidStr.isEmpty())  ? Integer.parseInt(rootidStr)  : 0;
    int relevel = (relevelStr != null && !relevelStr.isEmpty())  ? Integer.parseInt(relevelStr)  : 0;
    int recnt   = (recntStr   != null && !recntStr.isEmpty())    ? Integer.parseInt(recntStr)    : 0;
%>
<h2>댓글 달기</h2>
<p style="font-size:12px;color:#888;margin-bottom:16px">
  원글번호: <%=rootid%> &nbsp;|&nbsp; 부모 글번호: <%=parentKey%> &nbsp;|&nbsp; 댓글 레벨: <%=relevel+1%>
</p>

<form method="post" action="gongji_rewrite.jsp">
  <input type="hidden" name="parentKey"  value="<%=parentKey%>">
  <input type="hidden" name="rootid"     value="<%=rootid%>">
  <input type="hidden" name="relevel"    value="<%=relevel%>">
  <input type="hidden" name="recnt"      value="<%=recnt%>">

  <div class="field-wrap">
    <label>제목</label>
    <input type="text" name="title" placeholder="댓글 제목 (예: re: 원글제목)" maxlength="70" required>
  </div>
  <div class="field-wrap">
    <label>내용</label>
    <textarea name="content" style="min-height:120px" placeholder="댓글 내용을 입력하세요" required></textarea>
  </div>
  <div class="btn-row">
    <button type="submit" class="btn btn-primary">댓글 등록</button>
    <a href="gongji_view.jsp?key=<%=rootid%>" class="btn">취소</a>
  </div>
</form>

<%@ include file="footer.jsp" %>
