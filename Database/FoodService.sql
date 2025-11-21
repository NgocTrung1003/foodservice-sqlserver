-- Check database if exists (delete)
-- select * from sys.databases
--select * from sys.sysprocesses where dbid=6
--kill 78
If exists (select * from sys.databases as db where db.name like 'FoodService')
	begin
		use master
		drop database FoodService
		print N'Delete database'
	end
Else
	print N'Database not exists'
go
--Create database FoodService
Create database FoodService
On
(Name = 'FoodService_data',
	FileName = 'C:\data\FoodService_data.mdf',
	Size = 10MB,
	MaxSize = 200MB,
	Filegrowth = 5MB
)
Log on
(Name = 'FoodService_log',
	FileName = 'C:\data\FoodService_log.ldf',
	Size = 5MB,
	MaxSize = 100MB,
	Filegrowth = 1MB
)
go
Use FoodService
go 
-- Create table
create table Error_log
(
	ID_Error int identity,
	Suser_Name varchar(100),
	Error_Number int,
	Error_Severity tinyint,
	Error_State tinyint,
	Error_Procedure varchar(100),
	Error_Line int,
	Error_Message varchar(max),
	Date datetime
)
create table Control
(
	ID_control int identity,
	Name_control char(3),
	Date datetime,
	constraint PK_Control primary key(ID_control)
)
Alter table dbo.Control add constraint FK_NameControl
		foreign key(Name_control) references dbo.Category_Control(Category_Control);
create table Category_Control
(
	Category_Control char(3) not null,
	constraint PK_Category_Control primary key(Category_Control)
)
alter table Category_Control add uuu nvarchar(20)
create table Admin_Information
(
	ID_Login char(5),
	Name_Bank nvarchar(30) not null,
	Account_Number varchar(30) not null,
	constraint PK_Login_Admin_Information primary key(ID_Login)
)
alter table dbo.Admin_Information add constraint FK_Login_Admin_Information
	foreign key(ID_Login) references dbo.Account_login (ID_Login);
alter table dbo.Admin_Information alter column Name_Bank nvarchar(100)
create table Food
(
	ID_Food char(5) not null,
	Name_Food nvarchar(200) not null,
	Category_Food char(5),
	Unit_Price money,
	Units_On_Order int,
	State bit,
	Date date,
	constraint PK_Food primary key(ID_Food)
)
Alter table dbo.Food add constraint DF_State_Food default '1' for state;
Alter table dbo.Food add constraint DF_UnitsOnOrder_Food default 0 for Units_On_Order;
Alter table dbo.Food add constraint FK_Food_Category 
			foreign key (Category_Food) references dbo.Category_Food(ID_Category) 
			on update cascade;
Alter table dbo.Food add constraint DF_Date_Food default getdate() for Date;
alter table Food alter column Name_Food nvarchar(50);
Create table Drink
(
	ID_Drink char(5) not null unique,
	Name_Drink nvarchar(200),
	Category_Drink char(5),
	Unit_Price money,
	Units_On_Order int,
	State bit,
	Date date,
	constraint PK_Drink primary key(ID_Drink)
)
Alter table dbo.Drink add constraint DF_State_Drink default '1' for state;
Alter table dbo.Drink add constraint DF_UnitsOnOrder_Drink default 0 for Units_On_Order;
Alter table dbo.Drink add constraint FK_Drink_Category 
			foreign key (Category_Drink) references dbo.Category_Drink(ID_Category)
			on update cascade;
Alter table dbo.Drink add constraint DF_Date_Drink default getdate() for Date;
create table Food_Picture
(
	ID_Food_Picture char(5) not null,
	Picture_1 varchar(300),
	Picture_2 varchar(300),
	Picture_3 varchar(300),
	constraint PK_Food_Picture primary key(ID_Food_Picture)
)
alter table dbo.Food_Picture add constraint FK_Food_Picture
		foreign key (ID_Food_Picture) references dbo.Food(ID_Food) 
		on update cascade on delete cascade;
Create table Drink_Picture
(
	ID_Drink_Picture char(5) not null,
	Picture_1 varchar(300),
	Picture_2 varchar(300),
	Picture_3 varchar(300),
	constraint PK_Drink_Picture primary key(ID_Drink_Picture)
)
alter table dbo.Drink_Picture add constraint FK_Drink_Picture
		foreign key (ID_Drink_Picture) references dbo.Drink(ID_Drink) 
		on update cascade on delete cascade;
Create table Category_Food
(
	ID_Category char(5) not null,
	Name_Category nvarchar(50) not null,
	Description nvarchar(500) null,
	constraint PK_Category_Food primary key(ID_Category)
)
Create table Category_Drink
(
	ID_Category char(5) not null,
	Name_Category nvarchar(50) not null,
	Description nvarchar(500) null,
	constraint PK_Category_Drink primary key(ID_Category)
)
Create table Discount
(
	ID_Discount char(8) not null,--VD: KM_??_24
	Name_Discount nvarchar(100) not null,
	Quantity tinyint,
	Description ntext,
	Start_Date date, 
	End_Date date,
	State bit,
	Discount varchar(4) not null,
	ID_State char(3),
	constraint PK_Discount primary key(ID_Discount)
)
alter table dbo.Discount alter column Description nvarchar(500);
alter table dbo.Discount add constraint DF_State_Discount default 1 for State;
Alter table dbo.Discount add constraint 
			DF_StartDate_Discount default getdate() for Start_Date;
Alter table dbo.Discount add constraint FK_StateCate_Discount
		foreign key (ID_State) references dbo.Category_State(ID_State) 
		on update cascade;
--drop table dbo.Category_State
Create table Category_State
(
	ID_State char(3) not null,
	Category_State varchar(20) not null,
	constraint PK_CategoryState primary key (ID_State)
)
insert into dbo.Category_State(ID_State,Category_State)
values('Nor','Normal'),('Spe','Special');
--drop table dbo.combo
Create table Combo
(
	ID_Combo char(5) not null,
	Name_Combo nvarchar(200),
	ID_Food char(5),
	ID_Drink char(5),
	Unit_Price money,
	Units_On_Order int,
	State bit,
	Date date,
	constraint PK_Combo primary key(ID_Combo)
)
alter table dbo.Combo alter column Name_Combo nvarchar(50);
Alter table dbo.Combo add constraint FK_Food_Combo 
		foreign key(ID_Food) references dbo.Food(ID_Food) on update cascade;
Alter table dbo.Combo add constraint FK_Drink_Combo 
		foreign key(ID_Drink) references dbo.Drink(ID_Drink) on update cascade;
Alter table dbo.Combo add constraint DF_State_Combo default '1' for state;
Alter table dbo.Combo add constraint DF_UnitsOnOrder_Combo default 0 for Units_On_Order;
Alter table dbo.Combo add constraint DF_Date_Combo default getdate() for Date;
create table Combo_Discount
(
	ID_Combo char(5),
	ID_Discount char(8),
	Price money,
	Dicount varchar(4),
	Price_Dicount money,
	State bit,
	constraint PK_Combo_Discount primary key(ID_Combo,ID_Discount)
)
alter table dbo.Combo_Discount add constraint FK_Combo_Code 
		foreign key (ID_Combo) references dbo.Combo(ID_Combo) on delete cascade on update cascade;
alter table dbo.Combo_Discount add constraint FK_Discount_Code
		foreign key (ID_Discount) references dbo.Discount(ID_Discount) on update cascade;
alter table dbo.Combo_Discount add constraint DF_State_Combo_Discount 
		default 1 for State;
alter table dbo.Combo_Discount add Date date;
alter table dbo.Combo_Discount add constraint DF_Date_Combo_Discount 
		default getdate() for Date;
alter table dbo.Combo_Discount add constraint UQ_Unique_Combo unique(ID_Combo);
alter table dbo.Combo_Discount add  Limit smallint;
create table Video
(
	ID_Video char(5),
	Link_video nvarchar(300) not null,
	Picture nvarchar(300),
	State bit,
	Date date,
	constraint PK_Video primary key(ID_Video)
)
Alter table dbo.Video add constraint DF_State_Video default 1 for State;
Alter table dbo.Video add constraint DF_Date_Video default getdate() for date;
--Drop table if exists dbo.Customer
create table Video_Detail
(
	ID_VideoDetail char(5),
	Topic_Name nvarchar(50),
	Preparation nvarchar(max),
	Description nvarchar(max),
	State bit,
	constraint PK_DetailVideo primary key(ID_VideoDetail)
)
Alter table dbo.Video_Detail add constraint FK_Video_Detail 
		foreign key(ID_VideoDetail) references dbo.Video(ID_Video)
		on delete cascade on update cascade;
alter table dbo.Video_Detail add constraint DF_State_Video_Detail
		default 1 for State;
create table Account
(
	ID_Account char(5),
	Last_Name nvarchar(40) not null,
	Frist_Name nvarchar(40) not null,
	Phone varchar(12) not null,
	Date date,
	Constraint PK_Account primary key(ID_Account)
)
Alter table dbo.Account add constraint DF_Date_Account default getdate() for Date;
create table Account_Detail_Registration
(
	ID_Account char(5),
	ID_Registration char(2),
	Link nvarchar(200)
	constraint PK_Account_Registration_Detail primary key(ID_Account,ID_Registration)
)
alter table dbo.Account_Detail_Registration add constraint FK_Account_Detail
		foreign key(ID_Account) references dbo.Account(ID_Account) on delete cascade;
alter table dbo.Account_Detail_Registration add constraint FK_Registration_Detail
		foreign key(ID_Registration) references dbo.Account_Registration(ID_Registration)
		on update cascade;
alter table dbo.Account_Detail_Registration add constraint DF_Registration_Detail
		default '##' for ID_Registration;
Create table Account_Registration
(
	ID_Registration char(2) not null,
	Name_Registration varchar(10) not null,
	constraint PK_Registration primary key (ID_Registration)
)
create table Account_login
(
	ID_Login char(5) not null,
	UserName nvarchar(100),
	PassWord varchar(60),
	ID_Position char(3),
	State bit,
	constraint PK_Login primary key(ID_Login)
)
Alter table dbo.Account_login add constraint FK_Account_login
		foreign key(ID_Login) references dbo.Account(ID_Account)
		on update cascade on delete cascade;
Alter table dbo.Account_login add constraint DF_State_Account_login
		default 1 for State;
Alter table dbo.Account_login add constraint FK_Position_Account_login
		foreign key(ID_Position) references dbo.Account_Position(ID_Position)
		on update cascade;
Alter table dbo.Account_login add constraint DF_Position_Account_login
		default 'CUS' for ID_Position;
alter table dbo.Account_login alter column UserName varchar(50)
Create table Account_Position
(
	ID_Position char(3) not null,
	Name_Position varchar(10) not null,
	constraint PK_Position_Account primary key(ID_Position)
)
create table Account_Discount_Special
(
	ID_Account char(5),
	ID_Discount char(8),
	Position char(3),
	Description_Special nvarchar(300)
	constraint PK_Account_Discount_Special primary key(ID_Account,ID_Discount)
)
alter table dbo.Account_Discount_Special add constraint FK_Account_Special
		foreign key(ID_Account) references dbo.Account(ID_Account) 
		on delete cascade on update cascade;
alter table dbo.Account_Discount_Special add constraint FK_Discount_Special
		foreign key(ID_Discount) references dbo.Discount(ID_Discount) on update cascade;
alter table dbo.Account_Discount_Special add Date date;
alter table dbo.Account_Discount_Special add constraint DF_Date_Account_Position_Special
		default getdate() for Date;
create table Video_Comment
(
	ID_Video char(5),
	ID_Account char(5),
	Comment nvarchar(max),
	Date datetime,
	State bit null,
	constraint PK_Comment primary key(ID_Video,ID_Account)
)
Alter table dbo.Video_Comment add constraint DF_Date_Comment
		default getdate() for Date;
Alter table dbo.Video_Comment add constraint FK_Video_Comment
		foreign key(ID_Video) references dbo.Video(ID_Video)
		on update cascade;
Alter table dbo.Video_Comment add constraint FK_Account_Comment
		foreign key(ID_Account) references dbo.Account(ID_Account)
		on update cascade;
alter table dbo.Video_Comment add constraint DF_State_Video_Comment
		default 1 for State;
create table Account_Address
(
	ID_Address int identity,
	ID_Account char(5),
	City nvarchar(50),
	District varchar(3) not null,
	Street nvarchar(50) not null,
	Number nvarchar(100) not null,
	Date date,
	constraint PK_Address primary key(ID_Address)
)
Alter table dbo.Account_Address add constraint DF_City_Address
		default N'Thành Phố Hồ Chí Minh' for City;
Alter table dbo.Account_Address add constraint FK_District_Address
		foreign key(District) references dbo.Account_Address_District(ID_District)
		on update cascade;
Alter table dbo.Account_Address add constraint FK_Account_Address
		foreign key(ID_Account) references dbo.Account(ID_Account)
		on update cascade;
alter table Account_Address add Rank tinyint;
Alter table dbo.Account_Address add constraint DF_Date_Address 
		default getdate() for date;
alter table dbo.Account_Address add Choose bit 
alter table dbo.Account_Address add constraint DF_Choose_Account_Address 
		default 0 for Choose;
create table Account_Address_District
(
	ID_District varchar(3),
	Name_District nvarchar(30),
	constraint PK_District primary key(ID_District)
)
--begin tran
create table Product
(
	ID_Product int identity,
	ID_Food char(5),
	ID_Drink char(5),
	Unit_Price money,
	State bit,
	constraint PK_Product primary key(ID_Product) 
)
Alter table dbo.Product add constraint FK_Food_Product
		foreign key(ID_Food) references dbo.Food(ID_Food) 
		on delete cascade on update cascade;
Alter table dbo.Product add constraint FK_Drink_Product
		foreign key(ID_Drink) references dbo.Drink(ID_Drink)
		on delete cascade on update cascade;
Alter table dbo.Product add constraint DF_Food_Product 
		default '#data' for ID_Food;
Alter table dbo.Product add constraint DF_Drink_Product 
		default '#data' for ID_Drink;  -- thêm ( card_combo và card_product ) chung lại bỏ vô mục giỏ hàng
create table Card_Product_Account
(
	ID_Account char(5),
	ID_Product int,
	Quantity smallint,
	Unit_Price money,
	State bit,
	Date datetime,
	Note nvarchar(50)
	constraint PK_Card_Product_Account primary key(ID_Account,ID_Product)
)
Alter table dbo.Card_Product_Account add constraint PK_Account_Card 
		foreign key(ID_Account) references dbo.Account(ID_Account)
		on delete cascade;
Alter table dbo.Card_Product_Account add constraint PK_Product_Card 
		foreign key(ID_Product) references dbo.Product(ID_Product)
		on delete cascade;
Alter table dbo.Card_Product_Account add constraint DF_Sate_Card_Product default 1 for State;
Alter table dbo.Card_Product_Account add constraint DF_Date_Card_Product default getdate() for Date
Alter table dbo.Card_Product_Account add constraint DF_Quantity_Card_Product default 1 for Quantity;
Alter table dbo.Card_Product_Account add constraint DF_Note_Card_Product default '#data' for Note;
alter table dbo.Card_Product_Account add CheckStateProduct bit;
alter table dbo.Card_Product_Account add constraint DF_StateProduct default 0 for CheckStateProduct;
create table Card_Combo_Account
(
	ID_Account char(5),
	ID_ComBo char(5),
	Quantity smallint,
	Unit_Price money,
	State bit,
	Date datetime,
	Note nvarchar(50)
	constraint PK_Card_Combo_Account primary key(ID_Account,ID_ComBo)
)
Alter table dbo.Card_Combo_Account add constraint PK_Account_Combo_Card 
		foreign key(ID_Account) references dbo.Account(ID_Account)
		on delete cascade;
Alter table dbo.Card_Combo_Account add constraint PK_Combo_Account_Card 
		foreign key(ID_ComBo) references dbo.Combo(ID_ComBo)
		on delete cascade;
Alter table dbo.Card_Combo_Account add constraint DF_Sate_Card_Combo_Account default 1 for State;
Alter table dbo.Card_Combo_Account add constraint DF_Date_Card_Combo_Account default getdate() for Date
Alter table dbo.Card_Combo_Account add constraint DF_Quantity_Card_Combo_Account default 1 for Quantity;
Alter table dbo.Card_Combo_Account add constraint DF_Note_Card_Combo_Account default '#data' for Note;
alter table dbo.Card_Combo_Account add CheckStateCombo bit;
alter table dbo.Card_Combo_Account add constraint DF_StateCombo default 0 for CheckStateCombo;
create table Card_Order
(
	--done when Payment is successful 
	ID_Order char(5) not null,
	ID_Account char(5),
	Total_Quantity smallint not null,
	Total_Sum money ,
	State_Order char(3),
	Date datetime,
	constraint PK_Card_Order primary key(ID_Order)
)
Alter table dbo.Card_Order add constraint FK_Account_Order 
		foreign key(ID_Account) references dbo.Account(ID_Account)
		on update cascade;
Alter table dbo.Card_Order add constraint FK_State_Order
		foreign key(State_Order) references dbo.Category_State_Order(ID_State)
		on update cascade;
Alter table dbo.Card_Order add constraint DF_Date_Order default getdate() for Date;
alter table dbo.Card_Order add Rank int;
alter table dbo.Card_Order alter column Total_Sum money not null;
alter table dbo.Card_Order alter column Address nvarchar(max);
create table Card_Bank
(
	ID_Bank varchar(5),
	Name_Bank nvarchar(30), 
	Link_Bank varchar(100)
	constraint PK_Bank_Card primary key(ID_Bank)
)
alter table dbo.Card_Bank alter column Name_Bank nvarchar(100)
create table Card_Order_Bank
(
	ID_Order char(5) unique,
	ID_Bank varchar(5),
	Admin_Login char(5),
	Total_Price money,
	State bit,
	constraint PK_Card_Order_Bank primary key (ID_Order,ID_Bank,Admin_Login)
)
alter table dbo.Card_Order_Bank add constraint FK_Order_Card_Order_Bank
	foreign key (ID_Order) references dbo.Card_Order(ID_Order);
alter table dbo.Card_Order_Bank add constraint FK_Bank_Card_Order_Bank
	foreign key (ID_Bank) references dbo.Card_Bank(ID_Bank);
alter table dbo.Card_Order_Bank add constraint DF_State_Card_Order_Bank
	default 0 for State;
create table Category_State_Order
(
	ID_State char(3),
	Name_State varchar(15),
	constraint PK_State_Orders primary key(ID_State)
)
create table Card_Order_Comment
(
	ID_Order_Comment char(5),
	Description nvarchar(300),
	constraint PK_comment_Order primary key(ID_Order_Comment)
)
ALter table dbo.Card_Order_Comment add constraint FK_comment_Order
		foreign key(ID_Order_Comment) references dbo.Card_Order(ID_Order)
		on delete cascade;
Alter table dbo.Card_Order_Comment add constraint DF_Description_Card_Order_Comment
		default '#data' for Description;
create table Card_Order_Discount
(
	ID_Order char(5),
	ID_Discount char(8),
	Constraint PK_Order_Discount primary key(ID_Order,ID_Discount)
)
Alter table dbo.Card_Order_Discount add constraint FK_Order_Card 
		foreign key (ID_Order) references dbo.Card_Order(ID_Order)
		on update cascade;
Alter table dbo.Card_Order_Discount add constraint FK_Discount_Card 
		foreign key (ID_Discount) references dbo.Discount(ID_Discount)
		on update cascade;
alter table dbo.Card_Order_Discount add State bit;
alter table dbo.Card_Order_Discount add constraint DF_Card_Order_Discount_State
		default 0 for State;
alter table dbo.Card_Order_Discount add Discount float;
alter table dbo.Card_Order_Discount add Suc_Del bit;
alter table dbo.Card_Order_Discount add constraint DF_Suc_Del_Card_Discount 
		default 0 for Suc_Del;
alter table dbo.Card_Order_Discount add constraint UQ_Order_Discount 
		unique(ID_Order);
create table Card_Order_Detail
(
	ID_Order char(5),
	Product char(5),
	Quantity smallint,
	Unit_Price money,
)
Alter table dbo.Card_Order_Detail add constraint FK_Card_Order_Detail
		foreign key(ID_Order) references dbo.Card_Order(ID_Order) 
		on delete cascade;
alter table dbo.Card_Order_Detail add State_Order char(3)
go
insert into dbo.Category_Control
values('ON'),('OFF');
go
select * from sys.databases
select * from sys.sysprocesses as dd where dd.dbid = 6