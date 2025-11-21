use FoodService
go
--insert, update, delete Account_Registration-------------------------------------------------------------------------------------------------
insert into dbo.Account_Registration(ID_Registration,Name_Registration)
values ('##','#data')
select * from dbo.Account_Registration
go
alter trigger tr_Account_Registration_UpperLetterFrist
on Account_Registration
after insert
as
begin
	set nocount on
	declare @temp_name varchar(10) = (select top 1 i.Name_Registration from inserted i)
	update Account_Registration
	set Name_Registration = upper(left(@temp_name,1)) + LOWER(SUBSTRING(@temp_name,2,LEN(@temp_name)))
	from inserted i
	where Account_Registration.ID_Registration = i.ID_Registration
end
go
alter proc sp_Account_Registration_insert
@Name_Registration varchar(10)
as
begin
	set nocount on
	declare @temp char(2)= upper(left(@Name_Registration,2))
	if exists (select * from dbo.Account_Registration where ID_Registration=@temp)
	begin
		print N'Invaild, @ID_Account had exist!!!!'
	end
	else
	begin
		if (@Name_Registration is null )
		begin
			Print N'@Name_Registration not null!!!!'
		end
		else if (@Name_Registration is not null )
		begin
			if (@Name_Registration = '#data')
			begin
				print N'Invaild #data'
			end
			else if (@Name_Registration != '#data')
			begin
				if(UPPER(@Name_Registration) != UPPER('facebook'))
				begin
					if(Len(@Name_Registration) > 2)
					begin
						declare @temp1 char(2) = upper(Left(@Name_Registration,2))
						insert into dbo.Account_Registration (ID_Registration,Name_Registration)
						values(@temp1,@Name_Registration)
						select * from dbo.Account_Registration where ID_Registration=@temp1
					end 
					else if (LEN(@Name_Registration) = 1 and @Name_Registration != ' ')
					begin
						declare @temp2 char(2) = concat_WS('',upper(@Name_Registration),'T')
						insert into dbo.Account_Registration (ID_Registration,Name_Registration)
						values(@temp2,@Name_Registration)
						select * from dbo.Account_Registration where ID_Registration=@temp2
					end 
					else if(LEN(@Name_Registration) = 2)
					begin
						insert into dbo.Account_Registration (ID_Registration,Name_Registration)
						values(@temp,@Name_Registration)
						select * from dbo.Account_Registration where ID_Registration=@temp
					end
					else if(LEN(@Name_Registration)= 0 or @Name_Registration = ' ')
					begin
						print N'Invaild!!!!'
					end
				end
				else
				begin
					insert into dbo.Account_Registration (ID_Registration,Name_Registration)
					values('FB',@Name_Registration)
					select * from dbo.Account_Registration where ID_Registration='FB'
				end
			end
		end
	end
end
go
alter proc sp_Account_Registration_delete
@Name_Registration varchar(10)
as
begin
	declare @temp char(2) = upper(left(@Name_Registration,2))
	if(@Name_Registration != 'Gmail' and @Name_Registration != 'Facebook' and @Name_Registration != '#data')
	begin
		if exists (select * from dbo.Account_Registration where ID_Registration=@temp)
		begin
			delete from dbo.Account_Registration
			where ID_Registration=@temp
			print N'success!!!'
		end
		else
		begin
			print N'Do not value!!!!'
		end
	end
	else
	begin
		print N'Invaild, warning delete!!!'
	end
end
go
-- insert, update, delete Account_Position-----------------------------------------------------------------------------------------------------------------
alter trigger tr_Account_Position_UpperletterFirst 
on Account_Position
after insert
as
begin
	set nocount on
	declare @temp_name varchar(10) = (select top 1 i.Name_Position from inserted i)
	update Account_Position
	set Name_Position = upper(left(@temp_name,1)) + LOWER(SUBSTRING(@temp_name,2,LEN(@temp_name)))
	from inserted i
	where Account_Position.ID_Position = i.ID_Position
end
go
alter trigger tr_Account_Position_warningDelete 
on Account_Position
instead of delete
as
begin
	set nocount on
	declare @temp char(3) = (select top 1 ID_Position from deleted)
	if (@temp = 'ADM' or @temp = 'CUS')
	begin
		print N'Not delete!!!!'
		print N'trigger: Account_Position_warningDelete'
	end
	else
	begin
		delete from Account_Position
		where ID_Position = (select ID_Position from deleted)
	end
end
go
alter proc sp_Account_Position_insert 
@Name_Position varchar(10)
as
begin
	set nocount on
	declare @temp char(3)= upper(left(@Name_Position,3))
	if not exists (select * from dbo.Account_Position where ID_Position = @temp)
	begin
		if(@Name_Position is not null)
		begin
			if(@Name_Position != '#data')
			begin
				if(Len(@Name_Position) >= 3 )
				begin
					insert into dbo.Account_Position(ID_Position,Name_Position)
					values(@temp,@Name_Position)
					select * from dbo.Account_Position where ID_Position = @temp
				end
				else if(Len(@Name_Position) = 2)
				begin
					set @temp = concat_ws('',upper(@Name_Position),'T')
					insert into dbo.Account_Position(ID_Position,Name_Position)
					values(@temp,@Name_Position)
					select * from dbo.Account_Position where ID_Position = @temp
				end
				else if(Len(@Name_Position) = 1 or @Name_Position = trim(' '))
				begin
					Print N'Invaild!!!!'
				end
			end
			else
			begin
				print N'Invaild #data!!!!!!'
			end
		end
		else
		begin
			print N'Invaild, @Name_Position not null!!!!'
		end
	end
	else
	begin
		print N'Do not value!!!!!'
	end
end
go
alter proc sp_Account_Position_delete
@Name_Position varchar(10)
as
begin
	declare @temp char(3) = upper(left(@Name_Position,3))
	if exists (select * from dbo.Account_Position where ID_Position=@temp)
	begin
		delete from dbo.Account_Position
		where ID_Position=@temp
		print N'success!!!'
	end
	else
	begin
		print N'Do not value!!!!'
	end
end
go
--insert, update, delete Account_Address_District----------------------------------------------------------------------------------------------
create proc sp_Account_Address_District_insertNumble
@District tinyint
as
begin
	if (@District is not null)
	begin
		if not exists (select * from dbo.Account_Address_District 
							where ID_District = CONCAT_WS('','Q',@District))
		begin
			if(@District > 0 and @District <= 12)
			begin
				insert into dbo.Account_Address_District(ID_District,Name_District)
				values(CONCAT_WS('','Q',@District),CONCAT_WS(' ',N'Quận',@District))
				print N'success!!!'
			end
			else
			begin
				print N'Invaild, @District between 1 and 12 '
			end
		end
		else
		begin
			print N'Invaild, ID_District had exist!!!'
		end
	end
	else
	begin
		print N'@District not null!!!'
	end
end
go
alter proc sp_Account_Address_District_insertLetter
@District nvarchar(30)
as
begin
	set nocount on
	begin try
	declare @temp1 nvarchar(30) = trim(lower(@District))
	if (@temp1 is not null and @temp1 != N'null')
	begin
		declare @Frist_temp nvarchar(4)=
			concat_Ws('',UPPER(LEFT(@temp1,1)),LOWER(SUBSTRING(@temp1,2,CHARINDEX(' ', @temp1)-2)))
		declare @Secon_temp nvarchar(5)=
			concat_ws('',UPPER(SUBSTRING(@temp1,CHARINDEX(' ', @temp1)+1,1)), 
			LOWER(SUBSTRING(@temp1,CHARINDEX(' ', @temp1)+2,LEN(@temp1)-CHARINDEX(' ', @temp1)-1)))
		declare @temp nvarchar(15) = concat_WS (' ',@Frist_temp,@Secon_temp)
		declare @Temp_ID varchar(3)=
			concat_ws('',UPPER(LEFT(@temp,1)), UPPER(SUBSTRING(@temp,CHARINDEX(' ', @temp)+1,1)))
		if not exists(select * from dbo.Account_Address_District where Name_District = concat_ws(' ',N'Quận',@temp))
		begin
				if(@temp = N'Nhà Bè')
				begin
					insert into dbo.Account_Address_District(ID_District,Name_District)
					values('NB',concat_ws(' ',N'Quận',@temp))
					Print N'success!!!!'
				end
				else
				if(@temp = N'Gò Vấp')
				begin
					insert into dbo.Account_Address_District(ID_District,Name_District)
					values('NV',concat_ws(' ',N'Quận',@temp))
					Print N'success!!!!'
				end
				else
				if(@temp = N'Bình Thạnh')
				begin
					insert into dbo.Account_Address_District(ID_District,Name_District)
					values('BT',concat_ws(' ',N'Quận',@temp))
					Print N'success!!!!'
				end
				else
				if(@temp = N'Tân Bình')
				begin
					insert into dbo.Account_Address_District(ID_District,Name_District)
					values('TB',concat_ws(' ',N'Quận',@temp))
					Print N'success!!!!'
				end
				else
				if(@temp = N'Phú Nhuận')
				begin
					insert into dbo.Account_Address_District(ID_District,Name_District)
					values('PN',concat_ws(' ',N'Quận',@temp))
					Print N'success!!!!'
				end
				else
				if(@temp = N'Tân Phú')
				begin
					insert into dbo.Account_Address_District(ID_District,Name_District)
					values('TP',concat_ws(' ',N'Quận',@temp))
					Print N'success!!!!'
				end
				else
				begin
					Print N'Not name!!!!'
				end
		end
		else
		begin
			Print N'Invaild, @Distric had exist!!!!'
		end
	end
	else if (@temp1 is null or @temp1 =N'null')
	begin
		print N'Invaild, @District not null!!!'
	end
	end try
	begin catch
		print N'Invaild!!!!'
	end catch
end
go
create proc sp_Account_Address_District_delete
@ID_District varchar(3)
as
begin
	if(@ID_District is not null)
	begin
		if exists (select * from dbo.Account_Address_District where ID_District=@ID_District)
		begin
			delete from Account_Address_District
			where ID_District=@ID_District
			print N'success!!!'
		end
		else
		begin
			print N'Not value!!!'
		end
	end
	else
	begin
		print N'Invaild, @ID_District not null!!!'
	end
end
go
--insert, update, delete account-------------------------------------------------------------------------------------------------------------------------
alter trigger tr_Account_upperLetterFirst_PhoneForm
on Account
for insert, update
as
begin
	set nocount on
	declare @temp_lastName nvarchar(40) = (select top 1 i.Last_Name from inserted i)
	declare @temp_FirstName nvarchar(50) = (select top 1 i.Frist_Name from inserted i)
	declare @temp varchar(12) = (select top 1 Phone from inserted)
	update Account
	set Last_Name = UPPER(LEFT(@temp_lastName,1)) + LOWER(SUBSTRING(@temp_lastName,2,LEN(@temp_lastName))),
		Frist_Name = upper(left(@temp_FirstName,1)) + LOWER(SUBSTRING(@temp_FirstName,2,LEN(@temp_FirstName))),
		Phone = concat_ws('-','0'+ SUBSTRING(@temp,1,3),SUBSTRING(@temp,4,3),SUBSTRING(@temp,7,3))
	from inserted i
	where Account.ID_Account = i.ID_Account
end
go
alter proc sp_Account_insert
@Last_Name nvarchar(40), @Frist_Name nvarchar(40), @Phone varchar(12)
as
begin
	set nocount on
	declare @temp char(5)
	if(@Phone is not null)
	begin
		if(LEN(@Phone) = 9 and SUBSTRING(@phone,1,1) != 0)
		begin
			declare @step tinyint = 1
			declare @temp1 char(1) = SUBSTRING(@phone,@step,@step)
			declare @temp2 varchar(9)
			while ASCII(@temp1) > 48 and ASCII(@temp1) <= 57
			begin
				if (ASCII(@temp1) < 48 and ASCII(@temp1) >= 57)
				begin
					set @temp2 = SUBSTRING(@Phone,1,@step)
					break;
				end
				else
				begin
					set @step += 1
					set @temp1 = SUBSTRING(@Phone,@step,1)
					set @temp2 = SUBSTRING(@Phone,1,@step)
				end
			end
			if (Len(@temp2) = 9)
			begin
				declare @temp_count int = (select COUNT(*) from dbo.Account)
				declare @temp_count2 int = @temp_count
				while @temp_count < @temp_count2 + 1
				begin
					set @temp_count += 1
					if(@temp_count <= 9)
					begin
						insert into dbo.Account (ID_Account,Last_Name,Frist_Name,Phone)
						values(CONCAT_WS('','AC00',@temp_count),@Last_Name,@Frist_Name,@Phone)
						set @temp_count2 = @temp_count2 - 1
						select * from dbo.account where ID_Account = CONCAT_WS('','AC00',@temp_count)
					end
					else if(@temp_count > 9 and @temp_count < 100)
					begin
						insert into dbo.Account (ID_Account,Last_Name,Frist_Name,Phone)
						values(CONCAT_WS('','AC0',@temp_count),@Last_Name,@Frist_Name,@Phone)
						set @temp_count2 = @temp_count2 - 1
						select * from dbo.account where ID_Account = CONCAT_WS('','AC0',@temp_count)
					end
					else if(@temp_count >= 100 and @temp_count < 1000)
					begin
						insert into dbo.Account (ID_Account,Last_Name,Frist_Name,Phone)
						values(CONCAT_WS('','AC',@temp_count),@Last_Name,@Frist_Name,@Phone)
						set @temp_count2 = @temp_count2 - 1
						select * from dbo.account where ID_Account = CONCAT_WS('','AC',@temp_count)
					end 
					else
					begin
						break;
					end
				end
			end
			else
			begin
				print N'Invaild, because @Phone has lettered!!!'
			end
		end
		else
		begin
			print N'Invaild, @Phone must have 9 letters and Frist Numble is not 0!!!'
		end
	end
	else
	begin
		print N'Invaild, @ID_Account not null, @Phone not null!!!'
	end
end
go
alter proc sp_Account_update
@ID_Account char(5), @Last_Name nvarchar(40) null, @Frist_Name nvarchar(40) null, @Phone varchar(9) null
as
begin
	set nocount on
	declare @temp_lastname nvarchar(40)=
				(select Last_Name from dbo.Account where ID_Account=@ID_Account)
	declare @temp_firstname nvarchar(40)=
				(select Frist_Name from dbo.Account where ID_Account=@ID_Account)
	declare @temp_phone varchar(9)=
				(select SUBSTRING(REPLACE(Phone,'-',''),2,LEN(Phone)) 
					from dbo.Account where ID_Account=@ID_Account)
	if exists (select * from dbo.Account where ID_Account=@ID_Account)
	begin
		if(@Last_Name != @temp_lastname)
		begin
			update Account
			set Last_Name = @Last_Name
			where ID_Account=@ID_Account
		end
		if(@Frist_Name != @temp_firstname)
		begin
			update Account
			set Frist_Name = @Frist_Name
			where ID_Account=@ID_Account
		end
		if(@Phone is not null)
		begin
			if(Len(@Phone) = 9 and SUBSTRING(@Phone,1,1) != 0)
			begin
				declare @step tinyint = 1
				declare @temp1 char(1) = SUBSTRING(@phone,@step,@step)
				declare @temp2 varchar(9)
				while ASCII(@temp1) > 48 and ASCII(@temp1) <= 57
				begin
					if (ASCII(@temp1) < 48 and ASCII(@temp1) >= 57)
					begin
						set @temp2 = SUBSTRING(@Phone,1,@step)
						break;
					end
					else
					begin
						set @step += 1
						set @temp1 = SUBSTRING(@Phone,@step,1)
						set @temp2 = SUBSTRING(@Phone,1,@step)
					end
				end
				if(LEN(@temp2) = 9)
				begin
					update Account
					set Phone=@Phone
					where ID_Account=@ID_Account
				end
				else
				begin
					Print N'Invaild, @Phone has lettered'
				end
			end
			else
			begin
				Print N'Invaild, @Phone must have 9 letters and Frist Numble is not 0!!!'
				update Account
				set Phone = @temp_phone
				where ID_Account=@ID_Account
			end
		end
			select * from dbo.Account where ID_Account=@ID_Account
	end
	else
	begin
		Print N'Invaild, not value!!!!'
	end
end
go
--insert, update Account_login--------------------------------------------------------------------------------------------------------------------------------
alter trigger tr_Account_login_insert
on Account
after insert
as
begin
	set nocount on
	declare @temp char(5) = (select top 1 i.ID_Account from inserted i)
	declare @tem_LastName nvarchar(9) =
				(select top 1 inserted.Last_Name from inserted)
	declare @tem_First nvarchar(10) =
				(select top 1 inserted.Frist_Name from inserted)
	declare @tem_Password nvarchar(60) =
				(select REPLACE(left(NEWID(),17),'-',''))
	insert into dbo.Account_login (ID_Login,UserName,PassWord)
	values(@temp,CONCAT_WS('',@tem_LastName,@tem_First),@tem_Password)
	print N'Account_login_insert: success'
end
go
create proc sp_Account_login_update
@ID_Login char(5),@UserName varchar(50)null, @PassWord varchar(60)null, @ID_Position char(3) null
as
begin
	set nocount on
	declare @temp_username varchar(50)=
				(select UserName from dbo.Account_login where ID_Login = @ID_Login)
	declare @temp_PassWord varchar(60)=
				(select PassWord from dbo.Account_login where ID_Login = @ID_Login)
	declare @temp_Position char(3)=
				(select ID_Position from dbo.Account_login where ID_Login = @ID_Login)
	if exists(select * from dbo.Account_login where ID_Login = @ID_Login)
	begin
		if(@UserName != @temp_username)
		begin
			update Account_login
			set UserName = @UserName
			where ID_Login=@ID_Login
		end
		if(@ID_Position != @temp_Position)
		begin
			update Account_login
			set ID_Position = @ID_Position
			where ID_Login=@ID_Login
		end
		if(@PassWord is not null)
		begin
			if(LEN(@PassWord) >= 10)
			begin
				update Account_login
				set PassWord=@PassWord
				where ID_Login=@ID_Login
			end
			else
			begin
				print N'Invaild, @PassWord >= 10 letters'
			end
		end
			select * from dbo.Account_login where ID_Login=@ID_Login
	end
	else
	begin
		print N'Do not value!!!!'
	end
end
go
alter proc sp_Account_login_stateOnOff
@ID_Account char(5)
as
begin
	if exists (select * from dbo.Account_login where ID_Login=@ID_Account)
	begin
		declare @temp bit = (select State from dbo.Account_login where ID_Login = @ID_Account)
		if (@temp = 1)
		begin
			update Account_login
			set State = 0
			where ID_Login = @ID_Account
			print N'OFF: '+ @ID_Account +'(Account)'
		end
		else
		begin
			update Account_login
			set State = 1
			where ID_Login = @ID_Account
			print N'ON: '+ @ID_Account +'(Account)'
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
--insert, update Account_Discount_Special---------------------------------------------------------------------------------------------------------------------------
alter proc sp_Account_Discount_Special_insert
@ID_Account char(5), @Description_Special varchar(300), @ID_Discount char(8)
as
begin
	set nocount on
	if(@ID_Account is not null and @Description_Special is not null and @ID_Discount is not null)
	begin
		declare @temp1 nvarchar(300) = 
				concat_ws('',upper(left(@Description_Special,1)),
				LOWER(SUBSTRING(@Description_Special,2,LEN(@Description_Special))))
		declare @temp char(3) =
				(select ID_Position from dbo.Account_login where ID_Login=@ID_Account)
		declare @temp2 char(3)=
				(select ID_State from dbo.Discount where ID_Discount=@ID_Discount)
		if(@temp2 = 'Spe')
		begin
			insert into Account_Discount_Special(ID_Account,Position,Description_Special,ID_Discount)
			values(@ID_Account,@temp,@temp1,@ID_Discount)
			select * from dbo.Account_Discount_Special where ID_Account=@ID_Account
		end
		else
		begin
			print N'Invaild, @ID_State of discount = Special!!!!'
		end
	end
	else
	begin
		print N'Invaild; @ID_Account not null, @Description_Special not null, @ID_Discount not null!!!'
	end
end
go
alter trigger tr_Account_Discount_Special_updatePosition
on Account_login
after update
as
begin
	set nocount on
	declare @temp char(3) = (select top 1 ID_Position from inserted)
	update Account_Discount_Special
	set Position = i.ID_Position
	from inserted i
	where Account_Discount_Special.ID_Account = i.ID_Login
	print N'Account_Discount_Special_updatePosition: success'
end
go
alter proc sp_Account_Discount_Special_update
@ID_Account char(5), @Description_Special nvarchar(300) null, @ID_Discount char(8)null
as
begin
	set nocount on
	if exists (select * from dbo.Account_Discount_Special where ID_Account=@ID_Account)
	begin
			declare @temp_des nvarchar(300)=
				(select Description_Special from dbo.Account_Discount_Special where ID_Account=@ID_Account)
			declare @temp_Discount char(8)=
				(select ID_Discount from dbo.Account_Discount_Special where ID_Account=@ID_Account)
			declare @temp1 nvarchar(300) = 
						concat_ws('',upper(left(@Description_Special,1)),
						LOWER(SUBSTRING(@Description_Special,2,LEN(@Description_Special))))
			if(@temp1 != @temp_des)
			begin
				update Account_Discount_Special
				set Description_Special = @temp1
				where ID_Account=@ID_Account
			end
			if(@temp_Discount != @ID_Discount)
			begin
				declare @temp2 char(3)=
					(select ID_State from dbo.Discount where ID_Discount=@ID_Account)
				if(@temp2 = 'Spe')
				begin
					update Account_Discount_Special
					set ID_Discount = @temp2
					where ID_Account=@ID_Account
				end
				else
				begin
					print N'Invaild, @ID_State of discount = Special!!!!'
				end
			end
				select * from dbo.Account_Discount_Special where ID_Account=@ID_Account
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
create proc sp_Account_Discount_Special_deleteAll
@ID_Account char(5)
as 
begin
	if exists(select * from dbo.Account_Discount_Special where ID_Account=@ID_Account)
	begin
		delete from Account_Discount_Special
		where ID_Account=@ID_Account 
		print N'success!!!'
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Account_Discount_Special_deleteDisAcc
@ID_Account char(5), @ID_Discount char(8)
as
begin
	set nocount on
	if exists (select * from dbo.Account_Discount_Special where ID_Account = @ID_Account
				and ID_Discount = @ID_Discount)
	begin
		delete from Account_Discount_Special
		where ID_Account=@ID_Account and ID_Discount = @ID_Discount
		print N'success'
	end
	else
	begin
		print N'Invaild, not value!!!'
		select ID_Account, COUNT(ID_Discount) as Total_Discount
		from dbo.Account_Discount_Special group by ID_Account
	end
end
go
--insert, update, delete Account_Detail_Registration---------------------------------------------------------------------------------------------------------------
alter trigger tr_Account_Detail_Registration_insert
on Account
after insert
as
begin
	set nocount on
	declare @temp1 char(5) = (select top 1 i.ID_Account from inserted i)
	insert into Account_Detail_Registration(ID_Account,Link)
	values(@temp1,'#data')
	print N'trigger: Account_Detail_Registration_insert'
end
go
alter proc sp_Account_Detail_Registration_update
@ID_Account char(5), @ID_Registration char(2), @Link nvarchar(200)
as
begin
	set nocount on
	declare @temp_Registration char(2)=
			(select ID_Registration from Account_Detail_Registration where ID_Account=@ID_Account)
	declare @temp_Link nvarchar(200)=
			(select Link from Account_Detail_Registration where ID_Account=@ID_Account)
	if exists(select * from dbo.Account_Detail_Registration where ID_Account=@ID_Account)
	begin
		if(@ID_Registration is not null and @Link is not null)
		begin
			if(@ID_Registration != '##')
			begin
				if (@ID_Registration!=@temp_Registration)
				begin
					update Account_Detail_Registration
					set ID_Registration = upper(@ID_Registration)
					where ID_Account=@ID_Account
				end
				if (@Link != @temp_Link)
				begin
					update Account_Detail_Registration
					set Link = @Link
					where ID_Account=@ID_Account
				end
					select * from dbo.Account_Detail_Registration where ID_Account=@ID_Account
			end
			else
			begin
				print N'Invaild, @ID_Registration != ##'
			end
		end
		else
		begin
			print N'Invaild, @ID_Registration not null, @Link not null!!!'
		end
	end
	else
	begin
		Print N'Invaild, not value!!!'
	end
end
go
--insert, update, delete Account_Address-----------------------------------------------------------------------------------------------------------------------------
alter proc sp_Account_Address_insert
@ID_Account char(5), @District varchar(3), @Street nvarchar(50), @NumHouse nvarchar(100)
as
begin
	set nocount on
	if exists (select * from dbo.Account where ID_Account=@ID_Account)
	begin
		if(@District is not null and @Street is not null and @NumHouse is not null)
		begin
			declare @temp1 tinyint = (select COUNT(*) from dbo.Account_Address where ID_Account=@ID_Account)
			if(@temp1 < 3)
			begin
				declare @temp2 int = @temp1
				while @temp1 < @temp2 + 1
				begin
					set @temp1 += 1;
					set @temp2 = @temp2 - 1;
				end
				if (@temp1 = 1)
				begin
					insert into Account_Address(ID_Account,District,Street,Number,Rank,Choose)
					values(@ID_Account,@District,@Street,@NumHouse,@temp1,1)
					select * from dbo.Account_Address where ID_Account=@ID_Account
				end
				else
				begin
					insert into Account_Address(ID_Account,District,Street,Number,Rank)
					values(@ID_Account,@District,@Street,@NumHouse,@temp1)
					select * from dbo.Account_Address where ID_Account=@ID_Account
				end
			end
			else
			begin
				select N'Address > 3, beacause invaild!!!!'
			end
		end
		else
		begin
			Print N'Invaild, @District not null, @Street not null, @NumHouse not null!!!'
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Account_Address_update
@ID_Account char(5),@rank tinyint ,@District varchar(3) null,
@Street nvarchar(50) null, @NumHouse nvarchar(100) null
as
begin
	declare @temp_district varchar(3) = 
			(select District from dbo.Account_Address where ID_Account=@ID_Account and Rank=@rank)
	declare @temp_street nvarchar(50) = 
			(select Street from dbo.Account_Address where ID_Account=@ID_Account and Rank=@rank)
	declare @temp_num nvarchar(100) = 
			(select Number from dbo.Account_Address where ID_Account=@ID_Account and rank=@rank)
	if exists (select * from dbo.Account_Address where ID_Account=@ID_Account)
	begin
		if(@temp_district != @District)
		begin
			update Account_Address
			set District = @District
			where ID_Account=@ID_Account and Rank=@rank
		end
		if(@temp_street != @Street)
		begin
			update Account_Address
			set Street = @Street
			where ID_Account=@ID_Account and Rank=@rank
		end
		if(@temp_num != @NumHouse)
		begin
			update Account_Address
			set Number = @NumHouse
			where ID_Account=@ID_Account and Rank=@rank
		end
			select * from dbo.Account_Address where ID_Account=@ID_Account and Rank=@rank
	end
	else
	begin
		print N'Invaild, not value!!!!!'
	end
end
go
alter proc sp_Account_Address_delete
@ID_Account char(5),@rank tinyint
as
begin
	set nocount on
	if exists(select * from dbo.Account_Address where ID_Account=@ID_Account)
	begin
		delete from dbo.Account_Address
		where ID_Account=@ID_Account and Rank=@rank;
		with temp_rank as(
				select a.ID_Account ,a.ID_Address,
				RANK() over (partition by a.ID_Account order by a.ID_Address) as 'Rank_1' 
				from dbo.Account_Address a)
		update Account_Address
		set Rank = temp.Rank_1
		from temp_rank temp
		where Account_Address.ID_Account = temp.ID_Account 
		and Account_Address.ID_Address=temp.ID_Address;
		print N'success'
		declare @temp3 bit = 
			(select Choose from dbo.Account_Address where ID_Account = @ID_Account and Rank = 1)
		if (@temp3 = 0)
		begin
			update Account_Address
			set Choose = 1
			where ID_Account = ID_Account and Rank = 1
		end
	end
	else
	begin
		print N'Invaild, not value!!!!'
	end
end
go
alter proc sp_Account_Address_choose
@ID_Account char(5), @Rank tinyint
as
begin
	if exists (select * from dbo.Account_Address where ID_Account = @ID_Account)
	begin
		if (@Rank = 1 or @Rank = 2 or @Rank = 3)
		begin
			update Account_Address
			set choose = 1
			where ID_Account = @ID_Account and Rank = @Rank
			if (select top 1 ID_Account from dbo.Account_Address where ID_Account = @ID_Account) = @ID_Account
			begin
				update Account_Address
				set choose = 0
				where ID_Account = @ID_Account and Rank != @Rank
				select * from dbo.Account_Address where ID_Account = @ID_Account
			end
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter trigger tr_Card_Order_insertForAddress
on Card_Order
for insert
as
begin
	set nocount on
	declare @temp char(5) = (select top 1 ID_Account from inserted)
	if exists (select * from dbo.Account_Address where ID_Account = @temp)
	begin
		print N'tr_Card_Order_insertForAddress: success'
	end
	else
	begin
		rollback tran;
		raiserror('Invaild, not address',2,1)
		return;
	end
end
go
--insert, update ,delete Admin_Information-----------------------------------------------------------------------------------------------------------------------------------------
alter trigger tr_Admin_Information_insert
on Account_Login
after update
as
begin
	set nocount on
	declare @temp char(5) = (select top 1 ID_Login from inserted)
	if (select top 1 ID_Position from inserted) = 'ADM'
	begin
		insert into Admin_Information(ID_Login,Name_Bank,Account_Number)
		values(@temp,'#data','#data')
		print N'Success, Admin_Information_insert'
	end
	else if(select top 1 ID_Position from inserted) = 'CUS'
	begin
		update Admin_Information
		set Name_Bank = '#data',
			Account_Number = '#data'
		from inserted i
		where Admin_Information.ID_Login = i.ID_Login
	end
end
go
alter proc sp_Admin_Information_update
@ID_Account_Admin char(5), @ID_Bank varchar(5) null,
@Account_Number varchar(30) null
as
begin
	if exists (select * from dbo.Admin_Information 
		where ID_Login = @ID_Account_Admin)
	begin
		declare @temp_Name nvarchar(100)
		select @temp_Name=Name_Bank from dbo.Card_Bank 
		where ID_Bank = @ID_Bank
		if (LEN(@temp_Name) > 0)
		begin
			update Admin_Information
			set Name_Bank = @temp_Name
			where ID_Login = @ID_Account_Admin
		end
		if (select top 1 Account_Number 
			from dbo.Admin_Information where ID_Login = @ID_Account_Admin) 
				!= @Account_Number
		begin
			declare @step tinyint = 1
			declare @temp1 char(1) = SUBSTRING(@Account_Number,@step,@step)
			declare @temp2 varchar(35)
			while ASCII(@temp1) > 48 and ASCII(@temp1) <= 57
			begin
				if (ASCII(@temp1) < 48 and ASCII(@temp1) >= 57)
				begin
					set @temp2 = SUBSTRING(@Account_Number,1,@step)
					break;
				end
				else
				begin
					set @step += 1
					set @temp1 = SUBSTRING(@Account_Number,@step,1)
					set @temp2 = SUBSTRING(@Account_Number,1,@step)
				end
			end
			if (LEN(@Account_Number) = LEN(@temp2))
			begin
				update Admin_Information
				set Account_Number = @Account_Number
				where ID_Login = @ID_Account_Admin
			end
			else
			begin
				print N'Invaild: ' + @temp2
			end
		end
			select * from dbo.Admin_Information where ID_Login = @ID_Account_Admin
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go