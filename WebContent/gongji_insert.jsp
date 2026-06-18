<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>

<h2>새 글 쓰기</h2>
<form method="post" action="gongji_write.jsp">
  <input type="hidden" name="key" value="INSERT">

  <div class="field-wrap">
    <label>제목</label>
    <input type="text" name="title" placeholder="제목을 입력하세요" maxlength="70" required>
  </div>
  <div class="field-wrap">
    <label>내용</label>
    <textarea name="content" placeholder="내용을 입력하세요" style="min-height:180px" required></textarea>
  </div>
  <div class="btn-row">
    <button type="submit" class="btn btn-primary">등록</button>
    <a href="gongji_list.jsp" class="btn">취소</a>
  </div>
</form>

<%@ include file="footer.jsp" %>
