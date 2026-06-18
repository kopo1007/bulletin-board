-- =============================================
--  공지사항 게시판 DB 초기화 스크립트
--  실행: mysql -u root -p mydb < init.sql
-- =============================================

-- 데이터베이스 생성 (없으면)
CREATE DATABASE IF NOT EXISTS mydb
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE mydb;

-- 기존 테이블 삭제 후 재생성
DROP TABLE IF EXISTS gongji;

CREATE TABLE gongji (
  id       INT         NOT NULL AUTO_INCREMENT PRIMARY KEY,
  title    VARCHAR(70) NOT NULL,
  date     DATE,
  content  TEXT,
  rootid   INT         DEFAULT 0,   -- 원글 id (댓글 그룹핑)
  relevel  INT         DEFAULT 0,   -- 댓글 깊이 (0=원글, 1=댓글, 2=대댓글)
  recnt    INT         DEFAULT 0,   -- 댓글 순서 (끼워넣기용)
  viewcnt  INT         DEFAULT 0    -- 조회수
) DEFAULT CHARSET=utf8mb4;

-- 샘플 데이터
INSERT INTO gongji(title, date, content, rootid, relevel, recnt, viewcnt) VALUES
  ('1월 신규 공지사항',      CURDATE(), '새해 첫 공지사항입니다.\n올 한 해도 잘 부탁드립니다!', 0, 0, 0, 0),
  ('2월 공지 - 시스템 점검', CURDATE(), '2월 20일 오후 11시~새벽 2시 정기 점검입니다.\n서비스가 일시 중단됩니다.', 0, 0, 0, 0),
  ('3월 행사 일정 안내',     CURDATE(), '3월 행사 일정을 안내드립니다.\n장소: 본관 3층 대강당\n시간: 오전 10시', 0, 0, 0, 0);

-- rootid = 자기 자신 id 로 업데이트
UPDATE gongji SET rootid = id WHERE relevel = 0;
