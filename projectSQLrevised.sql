-- Oracle SQL*Plus / SQLcl: run only in a fresh sample schema.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

--create the tables
CREATE TABLE Play (
  HmPlyID NUMBER(20),
  Play_name VARCHAR2(45),
  Author VARCHAR2(45),
  PRIMARY KEY(HmPlyID)
);

CREATE TABLE Member (
  idMember NUMBER(20),
  FirstName VARCHAR2(45),
  Surname VARCHAR2(45),
  Address VARCHAR2(20),
  PhoneNo VARCHAR2(25),
  PRIMARY KEY(idMember)
);

CREATE TABLE Job (
  JobId NUMBER(20),
  jobname varchar(45),
PRIMARY KEY(JobId)
);

CREATE TABLE adjudicator (
  idadjudicator NUMBER(20),
  Name NVARCHAR2(45),
  PRIMARY KEY(idadjudicator)
);

CREATE TABLE Accounts (
  Play_HmPlyID NUMBER(20),
  income NUMBER(20),
  expenditure NUMBER(20)  ,
  PRIMARY KEY(Play_HmPlyID),
  FOREIGN KEY(Play_HmPlyID)
    REFERENCES Play(HmPlyID)
);

CREATE TABLE Casting (
  Members_idMember NUMBER(20),
  Play_HmPlyID NUMBER(20),
  Job_JobId NUMBER(20),
  pDate DATE,
  PRIMARY KEY(Members_idMember, Play_HmPlyID, Job_JobId),
  FOREIGN KEY(Members_idMember)
    REFERENCES Member(idMember),
  FOREIGN KEY(Play_HmPlyID)
    REFERENCES Play(HmPlyID),
  FOREIGN KEY(Job_JobId)
    REFERENCES Job(JobId)  
);

CREATE TABLE Awards (
  idAwards NUMBER(20),
  Cstng_Jb_JobId NUMBER(20),
  Csting_Ply_HmPlyID NUMBER(20),
  Casting_Member_idMember NUMBER(20),
  Award_Name VARCHAR2(45),
  PRIMARY KEY(idAwards),
  FOREIGN KEY(Casting_Member_idMember, Csting_Ply_HmPlyID, Cstng_Jb_JobId)
    REFERENCES Casting(Members_idMember, Play_HmPlyID, Job_JobId)
);

CREATE TABLE Festivals (
  idFstvls NUMBER(20),
  Csting_Ply_HmPlyID NUMBER(20),
  Casting_Member_idMember NUMBER(20),
  Cstng_Jb_JobId NUMBER(20),
  adjudicator_idadjudicator NUMBER(20),
  Festival_name VARCHAR2(45),
  Festivaldate DATE,
  PRIMARY KEY(idFstvls, Csting_Ply_HmPlyID, Casting_Member_idMember, Cstng_Jb_JobId),
  FOREIGN KEY(adjudicator_idadjudicator)
    REFERENCES adjudicator(idadjudicator),
  FOREIGN KEY(Casting_Member_idMember, Csting_Ply_HmPlyID, Cstng_Jb_JobId)
    REFERENCES Casting(Members_idMember, Play_HmPlyID, Job_JobId)
    );

CREATE TABLE winners (
  Awards_idAwards NUMBER(20),
  Festivals_idFstvls NUMBER(20),
  Festival_PlayId NUMBER(20),
  Festival_MemberId NUMBER(20),
  Festival_JobId NUMBER(20),
  PRIMARY KEY(Festivals_idFstvls, Festival_PlayId, Festival_MemberId, Festival_JobId, Awards_idAwards),
  FOREIGN KEY(Awards_idAwards)
    REFERENCES Awards(idAwards),
  FOREIGN KEY(Festivals_idFstvls, Festival_PlayId, Festival_MemberId, Festival_JobId)
    REFERENCES Festivals(idFstvls, Csting_Ply_HmPlyID, Casting_Member_idMember, Cstng_Jb_JobId)
);

--create an Index for members

Create Index idx_member ON member(surname);


--populate the tables
--for play
INSERT INTO Play VALUES (1,'The Beauty Queen of Lehnane','Enda McDonagh');
INSERT INTO Play VALUES (2,'Shining City','Conor McPherson');
INSERT INTO Play VALUES (3,'The Chasitiute','J B Keane');
INSERT INTO Play VALUES (4,'The History Boys','Alan Bennett');
INSERT INTO Play VALUES (5,'The Seafarer','Conor McPherson');
INSERT INTO Play VALUES (6,'Angels in America','');

--for Member
INSERT INTO Member VALUES (1,'Alex','Example','Kivvy','555-0101');
INSERT INTO Member VALUES (2,'Robin','Example','Kivvy','555-0102');
INSERT INTO Member VALUES (3,'Sam','Example','Aughvas','555-0103');
INSERT INTO Member VALUES (4,'Jules','Example','Aughvas','555-0104');
INSERT INTO Member VALUES (5,'Taylor','Example','Arva','555-0105');
INSERT INTO Member VALUES (6,'Casey','Example','Kivvy','555-0106');
-- for adjudicator
INSERT INTO adjudicator VALUES (1,'Adjudicator One');
INSERT INTO adjudicator VALUES (2,'Adjudicator Two');
INSERT INTO adjudicator VALUES (3,'Adjudicator Three');
INSERT INTO adjudicator VALUES (4,'Adjudicator Four');
INSERT INTO adjudicator VALUES (5,'Adjudicator Five');

--for Accounts
INSERT INTO Accounts VALUES (1,10000, 5000);
INSERT INTO Accounts VALUES (2,9000, 6000);
INSERT INTO Accounts VALUES (3,15000, 3000);
INSERT INTO Accounts VALUES (4,12000, 2000);
INSERT INTO Accounts VALUES (5,11000, 5000);
--job
INSERT INTO Job VALUES (1,'Director');
INSERT INTO Job VALUES (2,'Cast');
INSERT INTO Job VALUES (3,'crew - lighting');
INSERT INTO Job VALUES (4,'crew - sound');
INSERT INTO Job VALUES (5,'crew- backstage');

--casting
INSERT INTO Casting VALUES (1,1,1,DATE '2011-05-10');
INSERT INTO Casting VALUES (2,2,2,DATE '2011-05-11');
INSERT INTO Casting VALUES (3,3,3,DATE '2011-05-10');
INSERT INTO Casting VALUES (4,4,4,DATE '2011-05-10');
INSERT INTO Casting VALUES (5,5,5,DATE '2011-05-10');

--Festivals
INSERT INTO Festivals VALUES (1,1,1,1,1,'Athlone',DATE '2011-05-10');
INSERT INTO Festivals VALUES (2,2,2,2,2,'Shercock',DATE '2011-05-11');
INSERT INTO Festivals VALUES (3,3,3,3,3,'Cavan',DATE '2009-05-12');
INSERT INTO Festivals VALUES (4,4,4,4,4,'Cootehill',DATE '2010-05-15');
INSERT INTO Festivals VALUES (5,5,5,5,5,'Ballinamore',DATE '2010-05-20');

--awards
INSERT INTO Awards VALUES (101,1,1,1,'Best Actor');
INSERT INTO Awards VALUES (102,2,2,2,'Best Set');
INSERT INTO Awards VALUES (103,3,3,3,'Best Play');
INSERT INTO Awards VALUES (104,4,4,4,'Best Director');
INSERT INTO Awards VALUES (105,5,5,5,'Best Lighting');

--winners
INSERT INTO winners VALUES (101,1,1,1,1);
INSERT INTO winners VALUES (102,2,2,2,2);
INSERT INTO winners VALUES (103,3,3,3,3);
INSERT INTO winners VALUES (104,4,4,4,4);
INSERT INTO winners VALUES (105,5,5,5,5);
COMMIT;

CREATE VIEW festival_awards AS
SELECT f.Festival_name, f.adjudicator_idadjudicator, a.idAwards, a.Award_name
FROM winners w
JOIN Festivals f
  ON f.idFstvls = w.Festivals_idFstvls
 AND f.Csting_Ply_HmPlyID = w.Festival_PlayId
 AND f.Casting_Member_idMember = w.Festival_MemberId
 AND f.Cstng_Jb_JobId = w.Festival_JobId
JOIN Awards a ON a.idAwards = w.Awards_idAwards;

--Inner Join queries

--Number 1 --Get the Nmaes of the adjudicators and the festivals they judged
SELECT  adjudicator.name, Festivals.Festival_name
FROM adjudicator
JOIN Festivals
ON idadjudicator=adjudicator_idadjudicator;

--Number 2 -- get the income for each play
SELECT  play.Play_name, accounts.income
FROM play
JOIN accounts
ON HmPlyID=Play_HmPlyID;

--Number 3 -- Get the names of plays and the awards they recieved
SELECT play.play_name, Awards.Award_name
FROM Play
JOIN Awards
ON HmPlyID=Csting_Ply_HmPlyID;

--Number 4 -- find the awards won at each festival
SELECT Festival_name, Award_name
FROM festival_awards;

---------OUTER JOIN QUERIES-------

--Left Outer Join--Number 1 When were plays last performed
SELECT Play.Play_name, MAX(Casting.pDate) AS last_performed
FROM Play
LEFT OUTER JOIN Casting ON Casting.Play_HmPlyID = Play.HmPlyID
GROUP BY Play.HmPlyID, Play.Play_name;

--Left Outer Join--Number 2 - What member won which award 
SELECT Awards.award_Name, Member.firstname, Member.Surname
FROM Awards
left outer JOIN member
ON Awards.Casting_Member_idMember = Member.idMember;

--right outer join--Number 1 get the adjudicator id for each award given
SELECT festival_awards.adjudicator_idadjudicator, Awards.Award_name
FROM festival_awards
RIGHT OUTER JOIN awards
ON festival_awards.idAwards = Awards.idAwards;

--right outer join -- Number 2 The amount that each play has earned and the total takings 

SELECT  Play_name,
SUM(income)
FROM play
Right outer JOIN accounts
ON HmPlyID=Play_HmPlyID
GROUP BY (Play_name);

 --FULL Outer join Number 1 -- list the Job skills of members by their ID Id No.
SELECT  Members_idMember,jobname
FROM Casting
FULL OUTER JOIN Job
ON Job_JobId=JobId;

 --FULL Outer join Number 2 --List the members By their Job ID
 
SELECT Job_JobId, Firstname, surname
FROM Casting
FULL OUTER JOIN member
ON Members_idMember=idMember;
 
 ------CUBE QUERY-- to see what Play and Author took in the most income

SELECT  Play_name, author,
SUM(income)
FROM play
JOIN accounts
ON HmPlyID=Play_HmPlyID
GROUP BY CUBE(Play_name, author);
 

----5 SUBQUERIES

-- Number 1: When was the Seafarer last performed
SELECT Play.Play_name, MAX(Casting.pDate) AS last_performed
FROM Play
LEFT OUTER JOIN Casting ON Casting.Play_HmPlyID = Play.HmPlyID
WHERE Play.Play_name = 'The Seafarer'
GROUP BY Play.HmPlyID, Play.Play_name;

--  Number 2: get the expenditure for Shining city

SELECT  play.Play_name, accounts.expenditure
FROM play
JOIN accounts
ON HmPlyID=Play_HmPlyID
WHERE play.Play_name = 'Shining City';

--Number 3: Get the contact details for each member from Kivvy

SELECT  firstname, Surname, phoneno
FROM Member
where address='Kivvy';

-- Number 4:-- What was the Award at the Cavan festival
SELECT Festival_name, Award_name
FROM festival_awards
WHERE Festival_name = 'Cavan';

--Number 5:  - What member won the award for best lighting?
SELECT Awards.award_Name, Member.firstname, Member.Surname
FROM Awards
left outer JOIN member
ON Awards.Casting_Member_idMember = Member.idMember
Where Awards.award_Name='Best Lighting';

--Number 6: -- Get the total expenditure for all playes
SELECT SUM(expenditure)
FROM accounts;

--Number 7: -- Get the average income for all playes
SELECT AVG(income)
 FROM accounts;





