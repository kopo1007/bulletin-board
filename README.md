# 공지사항 게시판 - 실습 세팅 가이드

## 파일 구성

```
bulletin-board/
├── init.sql                    ← DB 초기화 SQL
└── WebContent/
    ├── db.jsp                  ← DB 연결 설정 (여기만 수정하면 됩니다)
    ├── makedata.jsp            ← 브라우저에서 DB/샘플 데이터 자동 생성
    ├── header.jsp              ← 공통 HTML 헤더 + CSS
    ├── footer.jsp              ← 공통 HTML 푸터
    ├── gongji_list.jsp         ← 목록 (검색, 페이지네이션, New 배지)
    ├── gongji_view.jsp         ← 글 보기 (조회수 증가, 댓글 목록)
    ├── gongji_insert.jsp       ← 새 글 쓰기 폼
    ├── gongji_write.jsp        ← 글 등록/수정 처리
    ├── gongji_update.jsp       ← 글 수정 폼
    ├── gongji_delete.jsp       ← 글 삭제 처리
    ├── gongji_reinsert.jsp     ← 댓글 쓰기 폼
    └── gongji_rewrite.jsp      ← 댓글 등록 처리
```

---

## 1. 필수 환경

| 항목 | 버전 |
|---|---|
| Java (JDK) | 11 이상 |
| Tomcat | 9 또는 10 |
| MySQL | 8.x |
| MySQL JDBC Driver | mysql-connector-j-8.x.jar |

---

## 2. DB 세팅

### 방법 A: SQL 파일로 직접 실행
```bash
mysql -u root -p < init.sql
```

### 방법 B: 브라우저에서 자동 생성
Tomcat 실행 후 아래 주소 접속:
```
http://localhost:8080/bulletin/makedata.jsp
```

---

## 3. db.jsp 수정

```jsp
static final String DB_URL  = "jdbc:mysql://localhost:3306/mydb?useSSL=false&serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
static final String DB_USER = "root";
static final String DB_PASS = "여기에_본인_비밀번호";
```

---

## 4. Tomcat에 배포

### Eclipse 사용 시
1. `Dynamic Web Project` 생성 → 이름: `bulletin`
2. `WebContent/` 안의 JSP 파일들을 그대로 복사
3. `mysql-connector-j-x.x.x.jar` → `WebContent/WEB-INF/lib/` 에 복사
4. Tomcat 서버에 Add and Deploy → 실행

### 직접 배포 시
```bash
cp -r WebContent/* $CATALINA_HOME/webapps/bulletin/
cp mysql-connector-j-*.jar $CATALINA_HOME/webapps/bulletin/WEB-INF/lib/
```

---

## 5. nginx + Tomcat 리버스 프록시 설정
> JSP는 반드시 Tomcat이 실행 중이어야 합니다.
> nginx는 앞단에서 요청을 받아 Tomcat으로 전달하는 역할을 합니다.

### 구조
```
클라이언트 → nginx (80/443포트) → Tomcat (8080포트)
```

### nginx 설정 예시 (/etc/nginx/sites-available/bulletin)
```nginx
server {
    listen 80;
    server_name your-domain.com;   # 도메인 또는 서버 IP

    # 정적 파일은 nginx가 직접 처리 (선택)
    # location /static/ {
    #     root /var/www/bulletin;
    # }

    # JSP 요청은 Tomcat으로 프록시
    location / {
        proxy_pass         http://localhost:8080/bulletin/;
        proxy_set_header   Host              $host;
        proxy_set_header   X-Real-IP         $remote_addr;
        proxy_set_header   X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto $scheme;

        # 한글 인코딩 유지
        proxy_set_header   Accept-Encoding   "";
        charset            utf-8;
    }
}
```

### 적용
```bash
sudo ln -s /etc/nginx/sites-available/bulletin /etc/nginx/sites-enabled/
sudo nginx -t          # 설정 문법 검사
sudo systemctl reload nginx
```

### Tomcat server.xml 확인 (필요 시)
`$CATALINA_HOME/conf/server.xml` 에서 Connector 확인:
```xml
<Connector port="8080" protocol="HTTP/1.1"
           URIEncoding="UTF-8"
           connectionTimeout="20000"
           redirectPort="8443" />
```
`URIEncoding="UTF-8"` 이 있어야 한글 파라미터가 깨지지 않아요.

---

## 6. 접속 주소

| 환경 | 주소 |
|---|---|
| Tomcat 직접 | http://localhost:8080/bulletin/gongji_list.jsp |
| nginx 경유 | http://your-domain.com/gongji_list.jsp |
| DB 초기화 | http://.../makedata.jsp |

---

## 7. 자주 발생하는 오류

| 오류 | 원인 | 해결 |
|---|---|---|
| ClassNotFoundException: com.mysql.cj.jdbc.Driver | JDBC 드라이버 없음 | WEB-INF/lib에 jar 복사 |
| Communications link failure | MySQL 미실행 또는 포트 오류 | MySQL 상태 확인, DB_URL 확인 |
| 한글 깨짐 | 인코딩 설정 누락 | Connector URIEncoding=UTF-8 추가 |
| 404 Not Found (nginx) | context path 불일치 | proxy_pass 경로 확인 |
