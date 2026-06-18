<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>공지사항 게시판</title>
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body { font-family: 'Malgun Gothic', sans-serif; font-size: 14px; background: #f4f6f8; color: #222; }
  .wrap { max-width: 860px; margin: 30px auto; background: #fff; border: 1px solid #dde1e6; border-radius: 8px; padding: 28px 32px; }
  h2 { font-size: 20px; font-weight: 600; margin-bottom: 18px; padding-bottom: 12px; border-bottom: 2px solid #1a5fa8; color: #1a5fa8; }
  table { width: 100%; border-collapse: collapse; margin-bottom: 14px; }
  th { background: #f0f4fa; font-size: 13px; font-weight: 600; color: #555; padding: 9px 10px; border-top: 1px solid #c8d3e0; border-bottom: 1px solid #c8d3e0; text-align: center; }
  td { padding: 9px 10px; border-bottom: 1px solid #eaeef3; font-size: 13px; vertical-align: middle; }
  tr:hover td { background: #f7f9fd; }
  .td-title { text-align: left; }
  a.list-title { color: #222; text-decoration: none; }
  a.list-title:hover { color: #1a5fa8; text-decoration: underline; }
  .badge-new { display:inline-block; font-size:10px; font-weight:700; background:#e8f0fe; color:#1a5fa8;
               border-radius:3px; padding:1px 5px; margin-left:5px; vertical-align:middle; }
  .badge-re  { color:#888; font-size:12px; margin-right:3px; }
  .cnt { color:#888; font-size:12px; text-align:center; }
  .btn { display:inline-block; padding:7px 18px; font-size:13px; border-radius:5px; cursor:pointer;
         border:1px solid #c8d3e0; background:#fff; color:#333; text-decoration:none; }
  .btn:hover { background:#f0f4fa; }
  .btn-primary { background:#1a5fa8; color:#fff; border-color:#1a5fa8; }
  .btn-primary:hover { background:#154e8e; }
  .btn-danger  { color:#b32323; border-color:#b32323; }
  .btn-danger:hover { background:#fff5f5; }
  .btn-sm { padding:4px 12px; font-size:12px; }
  .toolbar { display:flex; justify-content:space-between; align-items:center; margin-bottom:10px; }
  .info-row { display:flex; gap:20px; font-size:12px; color:#666; margin-bottom:14px; }
  .field-wrap { margin-bottom:14px; }
  .field-wrap label { display:block; font-size:12px; color:#666; margin-bottom:5px; font-weight:600; }
  .field-wrap input[type=text], .field-wrap textarea {
    width:100%; border:1px solid #c8d3e0; border-radius:5px; padding:8px 10px;
    font-size:13px; font-family:inherit; }
  .field-wrap textarea { resize:vertical; min-height:120px; }
  .view-content { white-space:pre-wrap; background:#f7f9fd; border:1px solid #eaeef3;
                  border-radius:6px; padding:14px 16px; font-size:13px; line-height:1.75; min-height:80px; margin-bottom:16px; }
  .btn-row { display:flex; gap:8px; flex-wrap:wrap; margin-top:10px; }
  .section-title { font-size:14px; font-weight:600; color:#444; margin:22px 0 10px; border-bottom:1px solid #eaeef3; padding-bottom:6px; }
  .comment { padding:10px 0; border-bottom:1px solid #f0f0f0; }
  .comment-header { display:flex; justify-content:space-between; font-size:12px; color:#888; margin-bottom:5px; }
  .comment-body { font-size:13px; line-height:1.65; }
  .re-indent1 { padding-left:22px; }
  .re-indent2 { padding-left:44px; }
  .comment-form { background:#f7f9fd; border:1px solid #eaeef3; border-radius:6px; padding:12px 14px; margin-top:14px; }
  .comment-form textarea { width:100%; border:1px solid #c8d3e0; border-radius:5px; padding:8px 10px;
    font-size:13px; font-family:inherit; resize:vertical; min-height:60px; margin-bottom:8px; }
  .re-notice { font-size:12px; color:#1a5fa8; margin-bottom:6px; font-weight:600; }
  .pager { text-align:center; margin-top:14px; }
  .pager a, .pager span { display:inline-block; padding:4px 10px; margin:0 2px; border:1px solid #dde1e6;
    border-radius:4px; font-size:13px; text-decoration:none; color:#333; }
  .pager .cur { background:#1a5fa8; color:#fff; border-color:#1a5fa8; }
  .search-row { display:flex; gap:8px; margin-bottom:12px; }
  .search-row input { flex:1; border:1px solid #c8d3e0; border-radius:5px; padding:7px 10px; font-size:13px; font-family:inherit; }
  .no-data { text-align:center; color:#999; padding:28px 0; font-size:13px; }
</style>
</head>
<body>
<div class="wrap">
