-- Schema: mirrors qsqlsrc/department.table and qsqlsrc/employee.table

CREATE TABLE DEPARTMENT
      (DEPTNO    CHAR(3)           NOT NULL,
       DEPTNAME  VARCHAR(36)       NOT NULL,
       MGRNO     CHAR(6)           NOT NULL,
       ADMRDEPT  CHAR(3)           NOT NULL,
       LOCATION  CHAR(16)          NOT NULL,
       PRIMARY KEY (DEPTNO));

CREATE TABLE EMPLOYEE
      (EMPNO       CHAR(6)         NOT NULL,
       FIRSTNME    VARCHAR(12)     NOT NULL,
       MIDINIT     CHAR(1)         NOT NULL,
       LASTNAME    VARCHAR(15)     NOT NULL,
       WORKDEPT    CHAR(3),
       PHONENO     CHAR(4),
       HIREDATE    DATE,
       JOB         CHAR(8),
       EDLEVEL     SMALLINT        NOT NULL,
       SEX         CHAR(1),
       BIRTHDATE   DATE,
       SALARY      DECIMAL(9,2),
       BONUS       DECIMAL(9,2),
       COMM        DECIMAL(9,2),
       PRIMARY KEY (EMPNO));

-- Departments

INSERT INTO DEPARTMENT VALUES ('A00', 'OLYMPUS ADMINISTRATION', '000010', 'A00', 'MOUNT OLYMPUS');
INSERT INTO DEPARTMENT VALUES ('B01', 'AEGEAN ENGINEERING',     '000050', 'A00', 'ATHENS');
INSERT INTO DEPARTMENT VALUES ('C01', 'DELPHI CONSULTING',      '000100', 'A00', 'DELPHI');
INSERT INTO DEPARTMENT VALUES ('D01', 'ELYSIUM DESIGN',         '000140', 'A00', 'CORINTH');
INSERT INTO DEPARTMENT VALUES ('E01', 'STYX OPERATIONS',        '000180', 'A00', 'SPARTA');

-- Department A00 — Olympus Administration

INSERT INTO EMPLOYEE VALUES ('000010', 'Zeus',       'K', 'Kronides',    'A00', '3210', '2015-01-15', 'PRES',     20, 'M', '1970-06-15', 72000.00, 3000.00, 3500.00);
INSERT INTO EMPLOYEE VALUES ('000020', 'Hera',       'A', 'Argeia',      'A00', '3220', '2015-03-20', 'VP',       18, 'F', '1972-04-10', 65000.00, 2800.00, 3200.00);
INSERT INTO EMPLOYEE VALUES ('000030', 'Iris',       'T', 'Aellopis',    'A00', '3230', '2018-06-01', 'CLERK',    14, 'F', '1990-11-22', 38000.00,  600.00,  800.00);
INSERT INTO EMPLOYEE VALUES ('000040', 'Persephone', 'K', 'Demeteris',   'A00', '3240', '2019-09-10', 'ANALYST',  16, 'F', '1991-03-21', 47000.00, 1150.00, 1450.00);

-- Department B01 — Aegean Engineering

INSERT INTO EMPLOYEE VALUES ('000050', 'Athena',     'P', 'Pallados',    'B01', '3250', '2016-02-14', 'MANAGER',  20, 'F', '1980-09-03', 62000.00, 2400.00, 2800.00);
INSERT INTO EMPLOYEE VALUES ('000060', 'Daedalus',   'M', 'Metion',      'B01', '3260', '2017-04-20', 'ENGINEER', 18, 'M', '1982-07-12', 56000.00, 1800.00, 2000.00);
INSERT INTO EMPLOYEE VALUES ('000070', 'Hephaestus', 'O', 'Aetnaios',    'B01', '3270', '2018-01-10', 'ENGINEER', 16, 'M', '1985-03-28', 52000.00, 1600.00, 1900.00);
INSERT INTO EMPLOYEE VALUES ('000080', 'Prometheus', 'I', 'Iapetides',   'B01', '3280', '2019-07-01', 'ENGINEER', 18, 'M', '1988-12-01', 54000.00, 1700.00, 1850.00);
INSERT INTO EMPLOYEE VALUES ('000090', 'Odysseus',   'L', 'Laertiades',  'B01', '3290', '2020-03-15', 'ANALYST',  16, 'M', '1990-05-20', 48000.00, 1200.00, 1500.00);
INSERT INTO EMPLOYEE VALUES ('000250', 'Poseidon',   'K', 'Kronides',    'B01', '3510', '2017-08-05', 'ENGINEER', 18, 'M', '1978-01-30', 58000.00, 2100.00, 2300.00);

-- Department C01 — Delphi Consulting

INSERT INTO EMPLOYEE VALUES ('000100', 'Apollo',     'L', 'Letoides',    'C01', '3300', '2016-05-01', 'MANAGER',  20, 'M', '1979-08-15', 60000.00, 2200.00, 2600.00);
INSERT INTO EMPLOYEE VALUES ('000110', 'Hermes',     'M', 'Atlantiades', 'C01', '3310', '2017-09-10', 'SALESREP', 16, 'M', '1986-02-28', 46000.00, 1400.00, 2200.00);
INSERT INTO EMPLOYEE VALUES ('000120', 'Artemis',    'D', 'Letoides',    'C01', '3320', '2018-11-01', 'ANALYST',  18, 'F', '1988-06-05', 50000.00, 1500.00, 1800.00);
INSERT INTO EMPLOYEE VALUES ('000130', 'Cassandra',  'P', 'Priamides',   'C01', '3330', '2019-02-14', 'ANALYST',  16, 'F', '1991-10-30', 44000.00, 1100.00, 1400.00);
INSERT INTO EMPLOYEE VALUES ('000260', 'Medea',      'A', 'Aeetes',      'C01', '3520', '2020-04-18', 'ANALYST',  16, 'F', '1993-07-14', 45000.00, 1050.00, 1350.00);

-- Department D01 — Elysium Design

INSERT INTO EMPLOYEE VALUES ('000140', 'Aphrodite',  'D', 'Cytherea',    'D01', '3340', '2016-08-20', 'MANAGER',  18, 'F', '1981-04-01', 58000.00, 2000.00, 2400.00);
INSERT INTO EMPLOYEE VALUES ('000150', 'Orpheus',    'C', 'Calliopes',   'D01', '3350', '2018-03-01', 'DESIGNER', 16, 'M', '1989-01-17', 46000.00, 1300.00, 1600.00);
INSERT INTO EMPLOYEE VALUES ('000160', 'Ariadne',    'M', 'Minoides',    'D01', '3360', '2019-06-15', 'DESIGNER', 16, 'F', '1992-08-08', 44000.00, 1100.00, 1500.00);
INSERT INTO EMPLOYEE VALUES ('000170', 'Calliope',   'M', 'Mnemosyne',   'D01', '3370', '2020-01-10', 'DESIGNER', 18, 'F', '1993-03-25', 42000.00, 1000.00, 1400.00);
INSERT INTO EMPLOYEE VALUES ('000270', 'Antigone',   'O', 'Oedipodes',   'D01', '3530', '2021-02-22', 'CLERK',    14, 'F', '1995-12-05', 37000.00,  650.00,  850.00);

-- Department E01 — Styx Operations

INSERT INTO EMPLOYEE VALUES ('000180', 'Ares',       'K', 'Kronides',    'E01', '3380', '2016-10-01', 'MANAGER',  16, 'M', '1983-11-11', 55000.00, 1900.00, 2100.00);
INSERT INTO EMPLOYEE VALUES ('000190', 'Perseus',    'D', 'Danaides',    'E01', '3390', '2018-05-20', 'OPERATOR', 14, 'M', '1991-07-04', 40000.00,  900.00, 1200.00);
INSERT INTO EMPLOYEE VALUES ('000200', 'Theseus',    'A', 'Aegeides',    'E01', '3400', '2019-09-01', 'OPERATOR', 14, 'M', '1992-02-14', 38000.00,  800.00, 1100.00);
INSERT INTO EMPLOYEE VALUES ('000210', 'Achilles',   'P', 'Pelides',     'E01', '3410', '2020-06-01', 'FIELDREP', 16, 'M', '1994-09-19', 42000.00, 1000.00, 1800.00);
INSERT INTO EMPLOYEE VALUES ('000220', 'Penelope',   'I', 'Icariades',   'E01', '3420', '2021-01-15', 'CLERK',    14, 'F', '1995-05-30', 36000.00,  700.00,  900.00);
INSERT INTO EMPLOYEE VALUES ('000230', 'Diomedes',   'T', 'Tydides',     'E01', '3430', '2020-11-08', 'OPERATOR', 14, 'M', '1993-06-22', 39000.00,  850.00, 1050.00);
INSERT INTO EMPLOYEE VALUES ('000280', 'Patroclus',  'M', 'Menoetides',  'E01', '3540', '2021-05-12', 'FIELDREP', 16, 'M', '1994-02-03', 41000.00,  950.00, 1700.00);

-- Constraints (added after data so inserts are not blocked by FK ordering)

ALTER TABLE DEPARTMENT
      ADD FOREIGN KEY ROD (ADMRDEPT)
          REFERENCES DEPARTMENT
          ON DELETE CASCADE;

ALTER TABLE EMPLOYEE
      ADD CONSTRAINT NUMBER
      CHECK (PHONENO >= '0000' AND PHONENO <= '9998');
