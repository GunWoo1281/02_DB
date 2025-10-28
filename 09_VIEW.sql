/* VIEW
 * 
 * 	- 논리적 가상 테이블
 * 	-> 테이블 모양을 하고는 있지만, 실제로 값을 저장하고 있진 않음.
 * 
 *  - SELECT문의 실행 결과(RESULT SET)를 저장하는 객체
 * 
 * 
 * ** VIEW 사용 목적 **
 *  1) 복잡한 SELECT문을 쉽게 재사용하기 위해.
 *  2) 테이블의 진짜 모습을 감출 수 있어 보안상 유리.
 * 
 * ** VIEW 사용 시 주의 사항 **
 * 	1) 가상의 테이블(실체 X)이기 때문에 ALTER 구문 사용 불가.
 * 	2) VIEW를 이용한 DML(INSERT,UPDATE,DELETE)이 가능한 경우도 있지만
 *     제약이 많이 따르기 때문에 조회(SELECT) 용도로 대부분 사용.
 * 
 * 
 *  ** VIEW 작성법 **
 *  CREATE [OR REPLACE] [FORCE | NOFORCE] VIEW 뷰이름 [컬럼 별칭]
 *  AS 서브쿼리(SELECT문)
 *  [WITH CHECK OPTION]
 *  [WITH READ OLNY];
 * 
 * 
 * 
 *  1) OR REPLACE 옵션 : 
 * 		기존에 동일한 이름의 VIEW가 존재하면 이를 변경
 * 		없으면 새로 생성
 * 
 *  2) FORCE | NOFORCE 옵션 : 
 *    FORCE : 서브쿼리에 사용된 테이블이 존재하지 않아도 뷰 생성
 *    NOFORCE(기본값): 서브쿼리에 사용된 테이블이 존재해야만 뷰 생성
 *    
 *  3) 컬럼 별칭 옵션 : 조회되는 VIEW의 컬럼명을 지정
 * 
 *  4) WITH CHECK OPTION 옵션 : 
 * 		옵션을 지정한 컬럼의 값을 수정 불가능하게 함.
 * 
 *  5) WITH READ OLNY 옵션 :
 * 		뷰에 대해 SELECT만 가능하도록 지정.
 * */

CREATE VIEW V_EMP
AS SELECT * FROM EMPLOYEE;

CREATE OR REPLACE VIEW V_EMP
AS
SELECT EMP_ID AS "사번",
EMP_NAME AS "이름",
NVL(DEPT_TITLE, '없음') AS "부서명",
JOB_NAME AS "직급명" FROM EMPLOYEE
JOIN JOB USING(JOB_CODE)
LEFT JOIN DEPARTMENT ON (DEPT_CODE = DEPT_ID)
ORDER BY "사번";

SELECT * FROM V_EMP WHERE "직급명"='대리';


CREATE TABLE DEPT_COPY2
AS SELECT * FROM DEPARTMENT;

CREATE OR REPLACE VIEW V_DCOPY2
AS SELECT DEPT_ID, LOCATION_ID FROM DEPT_COPY2;

SELECT * FROM V_DCOPY2;

INSERT INTO V_DCOPY2
VALUES('DO','L2');

SELECT * FROM DEPT_COPY2;


CREATE SEQUENCE emp_seq
       INCREMENT BY 5
       START WITH 100
       NOMINVALUE
       MAXVALUE 150
       NOCYCLE
       NOCACHE
       NOORDER;

CREATE TABLE TB_TEST(
	TEST_NO NUMBER PRIMARY KEY,
	TEST_NAME VARCHAR2(20) NOT NULL
);


SELECT emp_seq.NEXTVAL
  FROM dual;

INSERT INTO TB_TEST VALUES(emp_seq.NEXTVAL,'TEST1');
INSERT INTO TB_TEST VALUES(emp_seq.NEXTVAL,'TEST2');
INSERT INTO TB_TEST VALUES(emp_seq.NEXTVAL,'TEST3');

SELECT * FROM TB_TEST;

UPDATE TB_TEST SET TEST_NO = emp_seq.NEXTVAL
WHERE TEST_NAME = 'TEST1';

SELECT * FROM TB_TEST;

ALTER SEQUENCE emp_seq
MAXVALUE 200;

DROP VIEW V_DCOPY2;
DROP SEQUENCE emp_seq;


/* INDEX(색인)
 * - SQL 구문 중 SELECT 처리 속도를 향상 시키기 위해 
 *   컬럼에 대하여 생성하는 객체
 * 
 * - 인덱스 내부 구조는 B* 트리(B-star tree) 형식으로 되어있음.
 * 
 *  
 * 
 * ** INDEX의 장점 **
 * - 이진 트리 형식으로 구성되어 자동 정렬 및 검색 속도 증가.
 * 
 * - 조회 시 테이블의 전체 내용을 확인하며 조회하는 것이 아닌
 *   인덱스가 지정된 컬럼만을 이용해서 조회하기 때문에
 *   시스템의 부하가 낮아짐.
 * 
 * 
 * ** 인덱스의 단점 **
 * - 데이터 변경(INSERT,UPDATE,DELETE) 작업 시 
 * 	 이진 트리 구조에 변형이 일어남
 *    -> DML 작업이 빈번한 경우 시스템 부하가 늘어 성능이 저하됨.
 * 
 * - 인덱스도 하나의 객체이다 보니 별도 저장공간이 필요(메모리 소비)
 * 
 * - 인덱스 생성 시간이 필요함.
 * 
 * 
 * 
 *  [작성법]
 *  CREATE [UNIQUE] INDEX 인덱스명
 *  ON 테이블명 (컬럼명[, 컬럼명 | 함수명]);
 * 
 *  DROP INDEX 인덱스명;
 * 
 * 
 *  ** 인덱스가 자동 생성되는 경우 **

 *  -> PK 또는 UNIQUE 제약조건이 설정된 컬럼에 대해 
 *    UNIQUE INDEX가 자동 생성된다. 

 * PK에 자동 생성되는 이유 : 기본 키는 중복을 허용하지 않고, NOT NULL이어야 하기 때문이다.
 * UNIQUE 제약조건 설정 컬럼에서 자동생성 되는 이유 : 중복을 허용하지 않는 고유 값을 보장해야하기 때문이다.
 * */

SELECT ROWID, EMP_ID, EMP_NAME FROM EMPLOYEE;

SELECT INDEX_NAME, TABLE_NAME, STATUS FROM USER_INDEXES;

CREATE TABLE TB_IDX_TEST(
	TEST_NO NUMBER PRIMARY KEY,
	TEST_ID VARCHAR2(20) NOT NULL
);

BEGIN
	FOR I IN 1..1000000
	LOOP
		INSERT INTO TB_IDX_TEST VALUES(I,'TEST'||I);
	END LOOP;
	COMMIT;
END;


SELECT * FROM TB_IDX_TEST;
SELECT count(*) FROM TB_IDX_TEST;	

SELECT * FROM TB_IDX_TEST
WHERE TEST_ID = 'TEST500000';


DROP TABLE TB_IDX_TEST;