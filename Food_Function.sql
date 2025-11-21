use FoodService
go
-- insert, update, delete Category_Food----------------------------------------------------------------------------------------------------------------------
insert into dbo.Category_Food(ID_Category,Name_Category,Description)
values('#data','#data','#data');
go
alter trigger tr_Category_Food_UpperFirstLetter
on Category_Food
for Insert, update
as
begin
	set nocount on
	declare @Name_temp nvarchar(50) = (select top 1 i.Name_Category from inserted i)
	declare @des_temp nvarchar(500) = (select top 1 i.Description from inserted i)
	update Category_Food
	set Name_Category =UPPER(LEFT(@Name_temp,1)) + SUBSTRING(@Name_temp,2,LEN(@Name_temp)),
		Description = UPPER(LEFT(@des_temp,1)) + SUBSTRING(@des_temp,2,LEN(@des_temp))
	from inserted i
	where Category_Food.ID_Category=i.ID_Category
end
go
select * from dbo.Category_Food
go
alter proc sp_Category_Food_insert
@Name_Category nvarchar(50), @Description nvarchar(500)
as
begin
	if (@Name_Category is not null)
	begin
		declare @temp_count smallint = (select count(*) from dbo.Category_Food 
				where ID_Category not in('#data'))
		declare @temp_count2 smallint = @temp_count
		while @temp_count < @temp_count2 + 1
		begin
			set @temp_count += 1
			if(@temp_count <= 9)
			begin
				insert into Category_Food(ID_Category,Name_Category,Description)
				values(CONCAT_WS('','CFO0',@temp_count),@Name_Category,@Description)
				set @temp_count2 = @temp_count2 - 1
				select * from dbo.Category_Food where ID_Category = CONCAT_WS('','CFO0',@temp_count)
			end
			else if (@temp_count > 9 and @temp_count <= 99)
			begin
				insert into Category_Food(ID_Category,Name_Category,Description)
				values(CONCAT_WS('','CFO',@temp_count),@Name_Category,@Description)
				set @temp_count2 = @temp_count2 - 1
				select * from dbo.Category_Food where ID_Category = CONCAT_WS('','CFO',@temp_count)
			end
			else
			begin
				print N'Invaild!!!!!'
				break;
			end
		end
	end
	else
	begin
		print N'Invaild, @Name_Category not null!!!!'
	end
end
go
alter proc sp_Category_Food_update
@ID_Category char(5), @Name_Category nvarchar(50) null, @Description nvarchar(500) null
as
begin
	declare @temp_name nvarchar(50)=
		(select Name_Category from dbo.Category_Food where ID_Category=@ID_Category)
	declare @temp_des nvarchar(500)=
		(select Description from dbo.Category_Food where ID_Category=@ID_Category)
	if (@ID_Category != '#data')
	begin
		if exists(select * from dbo.Category_Food where ID_Category=@ID_Category)
		begin
			if (@Name_Category != @temp_name)
			begin
				update Category_Food
				set Name_Category=@Name_Category
				where ID_Category=@ID_Category
			end
			if(@Description != @temp_des)
			begin
				update Category_Food
				set Description=@Description
				where ID_Category=@ID_Category
			end
				select * from dbo.Category_Food where ID_Category=@ID_Category
		end
		else
		begin
			print N'Invaild, not value!!!'
		end
	end
	else
	begin
		print N'Invaild #data!!!'
	end
end
go
alter proc sp_Category_Food_delete
@ID_Category char(5)
as
begin
	set nocount on;
	if(@ID_Category != '#data')
	begin
		if exists (select * from dbo.Category_Food where ID_Category=@ID_Category)
		begin
			declare @temp_count tinyint =
					(select CONVERT(tinyint,RIGHT(ID_Category,2)) from dbo.Category_Food 
					where ID_Category not in('#data') and ID_Category = @ID_Category)
			declare @tem_count1 tinyint = @temp_count
			declare @temp_count2 tinyint =
					(select count(ID_Category) from dbo.Category_Food 
					where ID_Category not in('#data'))
			delete from dbo.Category_Food where ID_Category=@ID_Category;
			while @temp_count < @temp_count2 
			begin
				set @temp_count += 1
				if(@temp_count <= 9)
				begin
					update Category_Food
					set ID_Category = CONCAT_WS('','CFO0', @tem_count1)
					where ID_Category = CONCAT_WS('','CFO0',@temp_count)
					set @tem_count1 = @temp_count
				end
				else if(@temp_count = 10)
				begin
					update Category_Food
					set ID_Category = CONCAT_WS('','CFO0', @tem_count1)
					where ID_Category = CONCAT_WS('','CFO',@temp_count)
					set @tem_count1 = @temp_count
				end
				else if(@temp_count > 10 and @temp_count < 100)
				begin
					update Category_Food
					set ID_Category = CONCAT_WS('','CFO', @tem_count1)
					where ID_Category = CONCAT_WS('','CFO',@temp_count)
					set @tem_count1 = @temp_count
				end
				else 
				begin
					print N'Invaild!!!'
					break;
				end
			end
		end
		else
		begin
			print N'Invaild, not value!!!'
		end
	end
	else
	begin
		print N'Invaild #data!!!'
	end
end
go
-- insert, update, delete Food-------------------------------------------------------------------------------------------------------------------
sp_help 'Food'
select * from dbo.food
insert into dbo.Food(ID_Food,Name_Food,Category_Food,Unit_Price,State)
values('#data','#data','#data',0,0);
go
create trigger tr_Food_UpperFirstLetter
on Food
after Insert
as
begin
	set nocount on
	declare @Name_temp nvarchar(50) = (select top 1 i.Name_Food from inserted i)
	update Food
	set Name_Food =UPPER(LEFT(@Name_temp,1)) + SUBSTRING(@Name_temp,2,LEN(@Name_temp))
	from inserted i
	where Food.ID_Food=i.ID_Food
	return;
end
go
alter proc sp_Food_insert
@Name_Food nvarchar(50), @Category_Food char(5), @Unit_Price smallint
as
begin
	set nocount on
	if (@Name_Food is not null and @Category_Food is not null)
	begin
		declare @count_temp smallint = (select count(*) from dbo.Food where ID_Food not in ('#data'))
		declare @count_temp2 smallint = @count_temp
		while @count_temp < @count_temp2 + 1 
		begin
			set @count_temp += 1
			if(@count_temp < 10)
			begin
				set @count_temp2 -= 1
				insert into Food(ID_Food,Name_Food,Category_Food,Unit_Price)
				values(CONCAT_WS('','FO00',@count_temp),@Name_Food,@Category_Food,@Unit_Price)
				select * from dbo.Food where ID_Food = CONCAT_WS('','FO00',@count_temp)
			end
			else if(@count_temp > 9 and @count_temp < 100)
			begin
				set @count_temp2 -= 1
				insert into Food(ID_Food,Name_Food,Category_Food,Unit_Price)
				values(CONCAT_WS('','FO0',@count_temp),@Name_Food,@Category_Food,@Unit_Price)
				select * from dbo.Food where ID_Food = CONCAT_WS('','FO0',@count_temp)
			end
			else if(@count_temp > 99 and @count_temp < 1000)
			begin
				set @count_temp2 -= 1
				insert into Food(ID_Food,Name_Food,Category_Food,Unit_Price)
				values(CONCAT_WS('','FO',@count_temp),@Name_Food,@Category_Food,@Unit_Price)
				select * from dbo.Food where ID_Food = CONCAT_WS('','FO',@count_temp)
			end
			else
			begin
				print N'Invaild!!!'
				break;
			end
		end
	end
	else
	begin
		print N'Invaild; @Name_Food not null, @Category_Food not null!!!!'
	end
end
go
alter proc sp_Food_update
@ID_Food char(5), @Name_Food nvarchar(50) null, @Category_Food char(5) null,
@Unit_Price smallint null
as
begin
	declare @Name_temp nvarchar(50) = 
		(select Name_Food from dbo.Food where ID_Food=@ID_Food)
	declare @CateFood_temp char(5) = 
		(select Category_Food from dbo.Food where ID_Food=@ID_Food)
	declare @Price_temp smallint = 
		(select Unit_Price from dbo.Food where ID_Food=@ID_Food)
	if (@ID_Food != '#data')
	begin
		if exists (select * from dbo.Food where ID_Food=@ID_Food)
		begin
			if (@Name_Food != @Name_temp )
			begin
				update Food
				set Name_Food=@Name_Food
				where ID_Food=@ID_Food
			end
			if (@CateFood_temp != @Category_Food)
			begin
				update Food
				set Category_Food=@Category_Food
				where ID_Food=@ID_Food
			end
			if (@Unit_Price != @Price_temp)
			begin
				update Food
				set Unit_Price=@Unit_Price
				where ID_Food=@ID_Food
			end
				select * from dbo.Food where ID_Food = @ID_Food
		end
		else
		begin
			print N'Invaild, not value!!!'
		end
	end
	else
	begin
		print N'Invaild #data!!!'
	end
end
go
alter proc sp_Food_StateOnOff
@ID_Food char(5)
as
begin
	set nocount on
	if (@ID_Food != '#data')
	begin
		declare @temp bit = (select State from dbo.Food where ID_Food=@ID_Food)
		if(@temp = 1)
		begin
			--update State_Food
			update Food
			set State = 0
			where ID_Food = @ID_Food
			--update State_Combo
			update Combo
			set State = 0
			where ID_Food = @ID_Food
			print N'OFF: '+ @ID_Food + '(Food)'
		end
		else
		begin
			--update state_Food 
			update Food
			set State = 1
			where ID_Food = @ID_Food
			print N'ON: '+ @ID_Food + '(Food)'
			--select Food
			select * from dbo.fn_selectFoodstate(@ID_Food)
		end
	end
	else
	begin
		print N'Invaild #data'
	end
end
go
create proc sp_Food_selectFood
as
begin
	select * from dbo.Food where State = 1
end
go
-- insert, update, delete (img location) Picture_Food-------------------------------------------------------------------------------------------------------------------------------
alter trigger tr_Food_Picture_insert
on Food
after insert
as
begin
	set nocount on
	declare @temp_ID char(5) = (select top 1 i.ID_Food from inserted i where i.ID_Food not in('#data'))
	insert into dbo.Food_Picture (ID_Food_Picture,Picture_1,Picture_2,Picture_3)
	values(@temp_ID,'#data','#data','#data')
	print N'trigger: Food_Picture_insert (success)'
end
go
alter proc sp_Food_Picture_update
@ID_Food_Picture char(5), @Pic_1 varchar(300) null , 
@pic_2 varchar(300)null , @pic_3 varchar(300) null
as
begin
	declare @temp1 varchar(300) = 
		(select ISNULL(Picture_1,'NULL') from dbo.Food_Picture where ID_Food_Picture=@ID_Food_Picture)
	declare @temp2 varchar(300) = 
		(select ISNULL(Picture_2,'NULL') from dbo.Food_Picture where ID_Food_Picture=@ID_Food_Picture)
	declare @temp3 varchar(300) =
		(select ISNULL(Picture_3,'NULL') from dbo.Food_Picture where ID_Food_Picture=@ID_Food_Picture)
	if exists (select * from dbo.Food_Picture where ID_Food_Picture=@ID_Food_Picture)
	begin
		if(@temp1 != @Pic_1)
		begin
			update Food_Picture
			set Picture_1=@Pic_1
			where ID_Food_Picture=@ID_Food_Picture
		end
		if(@temp2 != @pic_2)
		begin
			update Food_Picture
			set Picture_2 = @pic_2
			where ID_Food_Picture=@ID_Food_Picture
		end
		if(@temp3 != @pic_3)
		begin
			update Food_Picture
			set Picture_3 = @pic_3
			where ID_Food_Picture=@ID_Food_Picture
		end
			select * from dbo.Food_Picture where ID_Food_Picture=@ID_Food_Picture
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Food_Picture_delete_PicLocation 
@ID_Food_Picture char(5),@Location tinyint
as
begin
	if exists (select * from dbo.Food_Picture where ID_Food_Picture=@ID_Food_Picture)
	begin
		if(@Location > 0 and @Location <= 3)
		begin
			if(@Location = 1)
				begin
					update Food_Picture
					set Picture_1 = '#data'
					where ID_Food_Picture=@ID_Food_Picture
				end
			else if(@Location = 2)
				begin
					update Food_Picture
					set Picture_2 = '#data'
					where ID_Food_Picture=@ID_Food_Picture
				end
			else
				begin
					update Food_Picture
					set Picture_3 = '#data'
					where ID_Food_Picture=@ID_Food_Picture
				end
			select * from dbo.Food_Picture where ID_Food_Picture=@ID_Food_Picture
		end
		Else
		begin
			Print N'Invalid, @Location between 1 and 3 !!!'
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
-- insert, update, delete Category_Drink------------------------------------------------------------------------------------------------------------------------
sp_help 'Category_Drink'
insert into dbo.Category_Drink(ID_Category,Name_Category,Description)
values('#data','#data','#data');
go
alter trigger tr_Category_Dink_UpperFirstLetter
on Category_Drink
for Insert,update
as
begin
	declare @Name_temp nvarchar(50) = (select top 1 i.Name_Category from inserted i)
	declare @des_temp nvarchar(500) = (select top 1 i.Description from inserted i)
	update Category_Drink
	set Name_Category =UPPER(LEFT(@Name_temp,1)) + SUBSTRING(@Name_temp,2,LEN(@Name_temp)),
		Description = UPPER(LEFT(@des_temp,1)) + SUBSTRING(@des_temp,2,LEN(@des_temp))
	from inserted i
	where Category_Drink.ID_Category=i.ID_Category
end
go
alter proc sp_Category_Drink_insert
@Name_Category nvarchar(50), @Description nvarchar(500)
as
begin
	if (@Name_Category is not null)
	begin
		declare @temp_count smallint = (select count(*) from dbo.Category_Drink 
					where ID_Category not in('#data'))
		declare @temp_count2 smallint = @temp_count
		while @temp_count < @temp_count2 + 1
		begin
			set @temp_count += 1
			if(@temp_count <= 9)
			begin
				insert into Category_Drink(ID_Category,Name_Category,Description)
				values(CONCAT_WS('','CDR0',@temp_count),@Name_Category,@Description)
				set @temp_count2 = @temp_count2 - 1
				select * from dbo.Category_Drink where ID_Category = CONCAT_WS('','CDR0',@temp_count)
			end
			else if (@temp_count > 9 and @temp_count <= 99)
			begin
				insert into Category_Drink(ID_Category,Name_Category,Description)
				values(CONCAT_WS('','CDR',@temp_count),@Name_Category,@Description)
				set @temp_count2 = @temp_count2 - 1
				select * from dbo.Category_Drink where ID_Category = CONCAT_WS('','CDR',@temp_count)
			end
			else
			begin
				print N'Invaild!!!!!'
				break;
			end
		end
	end
	else
	begin
		print N'Invaild, @Name_Category not null!!!!'
	end
end
go
alter proc sp_Category_Drink_update 
@ID_Category char(5), @Name_Category nvarchar(50) null, @Description nvarchar(500) null
as
begin
	declare @namTem nvarchar(50) = 
		(select ca.Name_Category from dbo.Category_Drink as ca where ca.ID_Category like @ID_Category)
	declare @DesTemp nvarchar(500)=
		(select ca.Description from dbo.Category_Drink as ca where ca.ID_Category like @ID_Category)
	if (@ID_Category != '#data')
	begin
		if exists(select * from dbo.Category_Drink where ID_Category=@ID_Category)
		begin
			if(@namTem != @Name_Category)
			begin
				update Category_Drink
				set Name_Category=@Name_Category
				where ID_Category=@ID_Category
			end
			if(@DesTemp != @Description)
			begin
				update Category_Drink
				set Description=@Description
				where ID_Category=@ID_Category
			end
				select * from dbo.Category_Drink where ID_Category=@ID_Category
		end
		else
		begin
			Print N'Invaild, not value!!!!'
		end
	end
	else
	begin
		print N'Invaild #data'
	end
end
go
alter proc sp_Category_Drink_delete
@ID_Category char(5)
as
begin
	set nocount on;
	if(@ID_Category != '#data' and len(@ID_Category) = 5 )
	begin
		if exists (select * from dbo.Category_Drink where ID_Category=@ID_Category)
		begin
			declare @temp_count tinyint =
					(select CONVERT(tinyint,RIGHT(ID_Category,2)) from dbo.Category_Drink 
					where ID_Category not in('#data') and ID_Category = @ID_Category)
			declare @tem_count1 tinyint = @temp_count
			declare @temp_count2 tinyint =
					(select count(ID_Category) from dbo.Category_Drink 
					where ID_Category not in('#data'))
			delete from dbo.Category_Drink where ID_Category=@ID_Category;
			while @temp_count < @temp_count2 
			begin
				set @temp_count += 1
				if(@temp_count <= 9)
				begin
					update Category_Drink
					set ID_Category = CONCAT_WS('','CDR0', @tem_count1)
					where ID_Category = CONCAT_WS('','CDR0',@temp_count)
					set @tem_count1 = @temp_count
				end
				else if(@temp_count = 10)
				begin
					update Category_Drink
					set ID_Category = CONCAT_WS('','CDR0', @tem_count1)
					where ID_Category = CONCAT_WS('','CDR',@temp_count)
					set @tem_count1 = @temp_count
				end
				else if(@temp_count > 10 and @temp_count < 100)
				begin
					update Category_Drink
					set ID_Category = CONCAT_WS('','CDR', @tem_count1)
					where ID_Category = CONCAT_WS('','CDR',@temp_count)
					set @tem_count1 = @temp_count
				end
				else 
				begin
					print N'Invaild!!!'
					break;
				end
			end
		end
		else
		begin
			print N'Invaild, not value!!!'
		end
	end
	else
	begin
		print N'Invaild #data!!!'
	end
end
go
-- insert, update, delete Drink-------------------------------------------------------------------------------------------------------
select * from dbo.Drink
insert into dbo.Drink(ID_Drink,Name_Drink,Category_Drink,Unit_Price,State)
values('#data','#data','#data',0,0);
go
alter trigger tr_Drink_UpperFirstLetter
on Drink
for Insert
as
begin
	set nocount on
	declare @Name_temp nvarchar(50) = (select top 1 i.Name_Drink from inserted i)
	update Drink
	set Name_Drink =UPPER(LEFT(@Name_temp,1)) + SUBSTRING(@Name_temp,2,LEN(@Name_temp))
	from inserted i
	where Drink.ID_Drink=i.ID_Drink
	return;
end
go
alter proc sp_Drink_insert
@Name_Drink nvarchar(50), @Category_Drink char(5), @Unit_Price int
as
begin
	set nocount on
	if (@Name_Drink is not null and @Category_Drink is not null)
	begin
		declare @count_temp smallint = 
			(select count(*) from dbo.Drink where ID_Drink not in ('#data'))
		declare @count_temp2 smallint = @count_temp
		while @count_temp < @count_temp2 + 1 
		begin
			set @count_temp += 1
			if(@count_temp < 10)
			begin
				set @count_temp2 -= 1
				insert into Drink(ID_Drink,Name_Drink,Category_Drink,Unit_Price)
				values(CONCAT_WS('','DR00',@count_temp),@Name_Drink,@Category_Drink,@Unit_Price)
				select * from dbo.Drink where ID_Drink = CONCAT_WS('','DR00',@count_temp)
			end
			else if(@count_temp > 9 and @count_temp < 100)
			begin
				set @count_temp2 -= 1
				insert into Drink(ID_Drink,Name_Drink,Category_Drink,Unit_Price)
				values(CONCAT_WS('','DR0',@count_temp),@Name_Drink,@Category_Drink,@Unit_Price)
				select * from dbo.Drink where ID_Drink = CONCAT_WS('','DR0',@count_temp)
			end
			else if(@count_temp > 99 and @count_temp < 1000)
			begin
				set @count_temp2 -= 1
				insert into Drink(ID_Drink,Name_Drink,Category_Drink,Unit_Price)
				values(CONCAT_WS('','DR',@count_temp),@Name_Drink,@Category_Drink,@Unit_Price)
				select * from dbo.Drink where ID_Drink = CONCAT_WS('','DR',@count_temp)
			end
			else
			begin
				print N'Invaild!!!'
				break;
			end
		end
	end
	else
	begin
		print N'Invaild; @Name_Drink not null, @Category_Drink not null!!!!'
	end
end
go
alter proc sp_Drink_update
@ID_Drink char(5), @Name_Drink nvarchar(50) null, @Category_Drink char(5) null, 
@Unit_Price int null
as
begin
	declare @Name_temp nvarchar(50) = (select Name_Drink from dbo.Drink where ID_Drink=@ID_Drink)
	declare @CateDrink_temp char(5) = (select Category_Drink from dbo.Drink  where ID_Drink=@ID_Drink)
	declare @Price_temp int = (select Unit_Price from dbo.Drink where ID_Drink=@ID_Drink)
	if (@ID_Drink != '#data' and @Category_Drink != '#data')
	begin
	if exists (select * from dbo.Drink where ID_Drink=@ID_Drink)
	begin
		if(@Name_temp != @Name_Drink)
		begin
			update Drink
			set Name_Drink=@Name_Drink
			where ID_Drink=@ID_Drink
		end
		if(@CateDrink_temp != @Category_Drink)
		begin
			update Drink
			set Category_Drink=@Category_Drink
			where ID_Drink=@ID_Drink
		end
		if(@Price_temp != @Unit_Price)
		begin
			update Drink
			set Unit_Price=@Unit_Price
			where ID_Drink=@ID_Drink
		end
			select * from dbo.Drink where ID_Drink=@ID_Drink
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
	end
	else
	begin
		Print N'Invaild #data!!!'
	end
end
go
alter proc sp_Drink_selectDrink
as
begin
	select * from dbo.Drink where State = 1
end
go
alter proc sp_Drink_StateOnOff
@ID_Drink char(5)
as
begin
	set nocount on
	if (@ID_Drink != '#data')
	begin
		declare @temp bit = (select State from dbo.Drink where ID_Drink=@ID_Drink)
		if(@temp = 1)
		begin
			--update State_Drink
			update Drink
			set State = 0
			where ID_Drink = @ID_Drink
			print N'OFF: '+ @ID_Drink +'(Drink)'
			--update State_Combo
			update Combo
			set State = 0
			where ID_Drink = @ID_Drink
		end
		else
		begin
			--update Drink
			update Drink
			set State = 1
			where ID_Drink = @ID_Drink
			print N'ON: '+ @ID_Drink +'(Drink)'
			--select combo
			select * from dbo.fn_selectDrinkstate(@ID_Drink)
		end
	end
	else
	begin
		print N'Invaild #data'
	end
end
go
-- insert, update, delete (img location) Picture_Drink--------------------------------------------------------------------------
alter trigger sp_Drink_Picture_insert
on Drink
after insert
as
begin
	set nocount on
	declare @temp1 char(5)= (select top 1 i.ID_Drink from inserted i)
	insert into dbo.Drink_Picture(ID_Drink_Picture,Picture_1,Picture_2,Picture_3)
	values(@temp1,'#data','#data','#data')
	print N'trigger: Drink_Picture_insert (success)'
end
go
alter proc sp_Drink_Picture_update
@ID_Drink_Picture char(5), @Pic_1 varchar(300)null , @pic_2 varchar(300)null,
@pic_3 varchar(300) null
as
begin
	declare @temp1 varchar(300) = 
		(select ISNULL(Picture_1,'NULL') from dbo.Drink_Picture where ID_Drink_Picture=@ID_Drink_Picture)
	declare @temp2 varchar(300) = 
		(select ISNULL(Picture_2,'NULL') from dbo.Drink_Picture where ID_Drink_Picture=@ID_Drink_Picture)
	declare @temp3 varchar(300) =
		(select ISNULL(Picture_3,'NULL') from dbo.Drink_Picture where ID_Drink_Picture=@ID_Drink_Picture)
	if exists (select * from dbo.Drink_Picture where ID_Drink_Picture=@ID_Drink_Picture)
	begin
		if(@temp1 != @Pic_1)
		begin
			update Drink_Picture
			set Picture_1=@Pic_1
			where ID_Drink_Picture=@ID_Drink_Picture
		end
		if(@temp2 != @pic_2)
		begin
			update Drink_Picture
			set Picture_2 = @pic_2
			where ID_Drink_Picture=@ID_Drink_Picture
		end
		if(@temp3 != @pic_3)
		begin
			update Drink_Picture
			set Picture_3 = @pic_3
			where ID_Drink_Picture=@ID_Drink_Picture
		end
			select * from dbo.Drink_Picture where ID_Drink_Picture=@ID_Drink_Picture
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Drink_Picture_delete_PicLocation 
@ID_Drink_Picture char(5),@Location tinyint
as
begin
	if exists (select * from dbo.Drink_Picture where ID_Drink_Picture=@ID_Drink_Picture)
	begin
		if(@Location > 0 and @Location <= 3)
		begin
			if(@Location = 1)
				begin
					update Drink_Picture
					set Picture_1 = '#data'
					where ID_Drink_Picture=@ID_Drink_Picture
				end
			else if(@Location = 2)
				begin
					update Drink_Picture
					set Picture_2 = '#data'
					where ID_Drink_Picture=@ID_Drink_Picture
				end
			else
				begin
					update Drink_Picture
					set Picture_3 = '#data'
					where ID_Drink_Picture=@ID_Drink_Picture
				end
			select * from dbo.Drink_Picture where ID_Drink_Picture=@ID_Drink_Picture
		end
		Else
		begin
			Print N'Invalid, @Location between 1 and 3 !!!'
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
-- insert, update, delete category_state: cat't activate function----------------------------------------------------------------------------------
alter trigger tr_category_state_warning
on Category_State
for insert, update, delete
as
begin
		rollback;
		Print N'Warning: cant delete, update, insert';
		return;
end
go
-- insert, update, delete Discount--------------------------------------------------------------------------------------------------------------
alter trigger tr_Discount_UpperFirstLetter
on Discount
for Insert
as
begin
	set nocount on
	declare @Name_temp nvarchar(100) = (select top 1 i.Name_Discount from inserted i)
	declare @des_temp nvarchar(500) = (select top 1 i.Description from inserted i)
	update Discount
	set Name_Discount =UPPER(LEFT(@Name_temp,1)) + SUBSTRING(@Name_temp,2,LEN(@Name_temp)),
		Description = UPPER(LEFT(@des_temp,1)) + SUBSTRING(@des_temp,2,LEN(@des_temp))
	from inserted i
	where Discount.ID_Discount=i.ID_Discount
end
go
select * from dbo.Discount
go
alter proc sp_Discount_insert
@ID_Discount char(2),@Name_Discount nvarchar(100), @Description nvarchar(500),
@Quantity smallint, @Limit_Time tinyint, @Discount tinyint, @ID_State char(3)
as
begin
	if(LEN(@ID_Discount) = 2)
	begin
		if(@Name_Discount is not null and @Discount is not null)
		begin
			if(@Discount <= 100)
			begin
				declare @temp_Limit_Time date
				set @temp_Limit_Time = DATEADD(DAY,@Limit_Time,GETDATE())
				declare @step tinyint = 1
				declare @temp1 char(1) = SUBSTRING(@ID_Discount,@step,@step)
				declare @temp2 varchar(2)
					while (ASCII(@temp1) < 48 or ASCII(@temp1) >= 57) and @step <= 2
					begin
						if (ASCII(@temp1) > 48 and ASCII(@temp1) <= 57)
						begin
							print N'False: ' + SUBSTRING(@ID_Discount,@step,1)
							break;
						end
						else
						begin
							set @temp2 = SUBSTRING(@ID_Discount,1,@step)
							set @step += 1
							set @temp1 = SUBSTRING(@ID_Discount,@step,1)
						end
					end
				if(LEN(@temp2) = 2)
				begin
					declare @temp_Discount varchar(4)
					set @temp_Discount = CONCAT_WS('',@Discount,'%')
					declare @ID_Dis char(8)= concat_ws('_','KM',upper(@ID_Discount),right(year(getdate()),2))
					insert into dbo.Discount(ID_Discount,Name_Discount,Quantity,Description,End_Date,Discount,ID_State)
					values(@ID_Dis,@Name_Discount,@Quantity,isnull(@Description,'#data'),
					@temp_Limit_Time,@temp_Discount,@ID_State)
					select * from dbo.Discount where ID_Discount = @ID_Dis
				end
				else
				begin
					print N'Invaild, not number!!!'
				end
			end
			else
			begin
				print N'Invaild, @Discount <= 100!!!'
			end
		end
		else
		begin
			print N'Invaild; @Name_Discount not null, @Discount not null!!!'
		end
	end
	else
	begin
		print N'Limit is 2 letters for ID_Discount!!!'
	end
end
go
alter proc sp_Discount_update
@ID_Discount char(8), @Name_Discount nvarchar(100) null, 
@Quantity tinyint null,@Description nvarchar(500) null,
@Limit_Time tinyint null, @Discount tinyint null, @ID_State char(3) null
as
begin
	declare @temp_name nvarchar(100) =
		(select Name_Discount from dbo.Discount where ID_Discount=@ID_Discount)
	declare @temp_quanlity tinyint =
		(select Quantity from dbo.Discount where ID_Discount=@ID_Discount)
	declare @temp_Des nvarchar(500) =
		(select Description from dbo.Discount where ID_Discount=@ID_Discount)
	declare @temp_limit_day tinyint =
		(select DATEDIFF(DAY,Start_Date,End_Date) from dbo.Discount where ID_Discount=@ID_Discount)
	declare @temp_discount tinyint =
		(select CONVERT(tinyint,LEFT(Discount,CHARINDEX('%',Discount)-1)) 
			from dbo.Discount where ID_Discount=@ID_Discount)
	declare @temp_ID_State char(3) =
		(select ID_State from dbo.Discount where ID_Discount=@ID_Discount)
	if exists (select * from dbo.Discount where ID_Discount=@ID_Discount)
	begin
		if(@temp_name != @Name_Discount)
		begin
			update Discount
			set Name_Discount=@Name_Discount
			where ID_Discount=@ID_Discount
		end
		if(@temp_quanlity != @Quantity)
		begin
			update Discount
			set Quantity=@Quantity
			where ID_Discount=@ID_Discount
		end
		if(@temp_Des != @Description)
		begin
			update Discount
			set Description=@Description
			where ID_Discount=@ID_Discount
		end
		if(@temp_limit_day != @Limit_Time)
		begin
			update Discount
			set End_Date= DATEADD(DAY,@Limit_Time,Start_Date)
			where ID_Discount=@ID_Discount
		end
		if(@temp_discount != @Discount)
		begin
			if(@Discount <= 100)
			begin
				update Discount
				set Discount=CONCAT_WS('',@Discount,'%')
				where ID_Discount=@ID_Discount
			end
			else
			begin
				update Discount
				set Discount=CONCAT_WS('',@temp_discount,'%')
				where ID_Discount=@ID_Discount
			end
		end
		if(@temp_ID_State != @ID_State)
		begin
			update Discount
			set ID_State=@ID_State
			where ID_Discount=@ID_Discount
		end
		select * from dbo.Discount where ID_Discount=@ID_Discount
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Discount_delete
@ID_Discount char(8)
as
begin
	if exists (select * from dbo.Discount where ID_Discount=ID_Discount)
	begin
		delete from dbo.Discount 
		where ID_Discount=@ID_Discount
		print N'success!!!'
	end
	else
	begin
		print N'Invaild, not value!!!!'
	end
end
go
alter proc sp_Discount_StateOnOff
@ID_Discount char(8)
as
begin
	set nocount on
	declare @temp bit = (select State from dbo.Discount where ID_Discount = @ID_Discount)
	if(@temp = 1)
	begin
		update Discount
		set State = 0
		where ID_Discount = @ID_Discount
		print N'OFF: '+ @ID_Discount + '(Discount)'
	end
	else
	begin
		update Discount
		set State = 1
		where ID_Discount = @ID_Discount
		print N'ON: '+ @ID_Discount + '(Discount)'
	end
end
go
alter trigger tr_Discount_updateQuantity
on Discount
for update
as
begin
	set nocount on
	if (select top 1 quantity from inserted) = 1
	begin
		update Discount
		set Quantity = 10
		from inserted i
		where Discount.ID_Discount = i.ID_Discount
		print N'tr_Discount_updateQuantity: success'
	end
	else
	begin
		return;
	end
end
go
-- insert, update, delete combo---------------------------------------------------------------------------------------------------------------------------------------------------------
alter trigger tr_Combo_UpperFristLetter
on Combo
after insert
as
begin
	set nocount on
	declare @Name_temp nvarchar(50) = (select top 1 i.Name_Combo from inserted i)
	update Combo
	set Name_Combo =UPPER(LEFT(@Name_temp,1)) + SUBSTRING(@Name_temp,2,LEN(@Name_temp))
	from inserted i
	where Combo.ID_Combo=i.ID_Combo
	return;
end
go
alter proc sp_Combo_insert 
@Name_Combo nvarchar(50), @ID_Food char(5),
@ID_Drink char(5), @Unit_Price int
as
begin
	declare @temp_food bit = (select State from dbo.Food where ID_Food = @ID_Food)
	declare @temp_Drink bit = (select State from dbo.Drink where ID_Drink = @ID_Drink)
	if (@temp_food = 1)
	begin
		if(@temp_Drink = 1)
		begin
			if (@ID_Food != '#data' and @ID_Drink != '#data')
			begin
				if(@Name_Combo is not null)
				begin
					declare @temp_count smallint = (select count(*) from dbo.Combo)
					declare @temp_count2 smallint = @temp_count
					while @temp_count < @temp_count2 + 1
					begin
						set @temp_count += 1
						if(@temp_count <= 9)
						begin
							insert into Combo(ID_Combo,Name_Combo,ID_Food,ID_Drink,Unit_Price)
							values(CONCAT_WS('','CBO0',@temp_count),@Name_Combo,@ID_Food,@ID_Drink,@Unit_Price)
							set @temp_count2 = @temp_count2 - 1
							select * from dbo.Combo where ID_Combo = CONCAT_WS('','CBO0',@temp_count)
						end
						else if (@temp_count > 9 and @temp_count <= 99)
						begin
							insert into Combo(ID_Combo,Name_Combo,ID_Food,ID_Drink,Unit_Price)
							values(CONCAT_WS('','CBO',@temp_count),@Name_Combo,@ID_Food,@ID_Drink,@Unit_Price)
							set @temp_count2 = @temp_count2 - 1
							select * from dbo.Combo where ID_Combo = CONCAT_WS('','CBO',@temp_count)
						end
						else
						begin
							print N'Invaild!!!!!'
							break;
						end
					end
				end
				else
				begin
					print N'Invaild, @Name_Combo not null!!!!'
				end
			end
			else
			begin
				print N'Invaild #data!!!'
			end
		end
		else
		begin
			print N'Invaild, Drink does not exist !!!'
		end
	end
	else
	begin
		print N'Food does not exist !!!'
	end
end
go
alter proc sp_Combo_update
@ID_Combo char(5), @Name_Combo nvarchar(50) null, @ID_Food char(5),
@ID_Drink char(5) null, @Unit_Price smallint null
as
begin
	declare @temp_name nvarchar(50) = (select Name_Combo from dbo.Combo where ID_Combo=@ID_Combo)
	declare @temp_price smallint = (select Unit_Price from dbo.Combo where ID_Combo=@ID_Combo)
	declare @temp_Food char(5) = (select ID_Food from dbo.Combo where ID_Combo=@ID_Combo)
	declare @temp_Dink char(5) = (select ID_Drink from dbo.Combo where ID_Combo=@ID_Combo)
	if exists (select * from dbo.Combo where ID_Combo=@ID_Combo)
	begin
		if(@temp_name != @Name_Combo)
		begin
			update Combo
			set Name_Combo=@Name_Combo
			where ID_Combo=@ID_Combo
		end
		if(@Unit_Price != @temp_price and @Unit_Price > 0)
		begin
			update Combo
			set Unit_Price = @Unit_Price
			where ID_Combo=@ID_Combo
		end
		else if(@Unit_Price < 0)
		begin
			print N'Invaild, @Unit_Price > 0 !!!!'
		end
		if(@ID_Food != @temp_Food and @ID_Food != '#data')
		begin
			update Combo
			set ID_Food = @ID_Food
			where ID_Combo=@ID_Combo
		end
		else if(@ID_Food = '#data')
		begin
			print N'Invaid, @ID_Food #data!!!'
		end
		if(@ID_Drink != @temp_Dink and @ID_Drink != '#data')
		begin
			update Combo
			set ID_Drink = @ID_Drink
			where ID_Combo=@ID_Combo
		end
		else if(@ID_Drink = '#data')
		begin
			print N'Invaid, @ID_Drink #data!!!'
		end
			select * from dbo.Combo where ID_Combo=@ID_Combo
	end
	else
	begin
			Print N'Invaild, not value!!!'
	end
end
go
create proc sp_combo_selectState
as
begin
	select * from dbo.combo where State = 1
end
go
alter function fn_selectFoodstate
(@ID_Food char(5))
returns table
as
return
(
	select cb.ID_Combo, f.ID_Food, f.State as 'State_Food', 
					dr.ID_Drink ,dr.State as 'State_Drink', 
					case 
						when f.State = 1 and dr.State = 1 then 'Enable_CheckStateCombo_ON'	
						when (f.State = 0 or f.State = 1)
						and (dr.State = 0 or dr.State = 1) then 'Disable'
					end as 'Result'
	from dbo.Combo cb
	join dbo.Food f on cb.ID_Food = f.ID_Food
	join dbo.Drink dr on cb.ID_Drink = dr.ID_Drink
	where f.ID_Food = @ID_Food
)
go
create function fn_selectDrinkstate
(@ID_Drink char(5))
returns table
as
return
(
	select cb.ID_Combo, f.ID_Food, f.State as 'State_Food', 
					dr.ID_Drink ,dr.State as 'State_Drink', 
					case 
						when f.State = 1 and dr.State = 1 then 'Enable_CheckStateCombo_ON'	
						when (f.State = 0 or f.State = 1)
						and (dr.State = 0 or dr.State = 1) then 'Disable'
					end as 'Result'
	from dbo.Combo cb
	join dbo.Food f on cb.ID_Food = f.ID_Food
	join dbo.Drink dr on cb.ID_Drink = dr.ID_Drink
	where dr.ID_Drink = @ID_Drink
)
go
alter proc sp_Combo_checkStateOnCombo
@ID_Combo char(5)
as
begin
	set nocount on
	if exists (select * from dbo.Combo where ID_Combo = @ID_Combo)
	begin
		declare @temp_food bit = (select f.State from dbo.Combo cb join dbo.Food f 
		on cb.ID_Food = f.ID_Food where cb.ID_Combo = @ID_Combo)
		declare @temp_Drink bit = (select d.State from dbo.Combo cb join dbo.Drink d
		on cb.ID_Drink = d.ID_Drink where cb.ID_Combo = @ID_Combo)
		if(@temp_Drink = 1 and @temp_food = 1)
		begin
			update Combo
			set State = 1
			where ID_Combo = @ID_Combo
			select cb.ID_Combo, f.ID_Food, f.State as 'State_Food',
					dr.ID_Drink, dr.State as 'State_Drink', 'Enable' as 'Result'
			from dbo.Combo cb 
			join dbo.Food f on cb.ID_Food = f.ID_Food
			join dbo.Drink dr on cb.ID_Drink = dr.ID_Drink
			where cb.ID_Combo = @ID_Combo
			print N'On: '+ @ID_Combo + '(Combo)'
		end
		else
		begin
			select cb.ID_Combo, f.ID_Food, f.State, dr.ID_Drink, dr.State, cb.State as 'Result'
			from dbo.Combo cb join dbo.Food f on cb.ID_Food = f.ID_Food
			join dbo.Drink dr on cb.ID_Drink = dr.ID_Drink
			where cb.ID_Combo = @ID_Combo
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
--insert, delete deleteALL update(Limit) combo_discount------------------------------------------------------------------------------------------------------------------------------
alter proc sp_Combo_Discount_insert
@ID_Combo char(5), @ID_Discount char(2),@Limit smallint
as
begin
	begin try
	declare @temp_ID_discount char(8) = Concat_WS('_','KM',@ID_Discount,right(YEAR(getdate()),2))
	if exists (select * from dbo.Combo where ID_Combo = @ID_Combo)
	begin
		if exists (select * from dbo.Discount where ID_Discount = @temp_ID_discount and ID_State = 'Spe')
		begin
			declare @temp_StateDis bit = (select State from dbo.Discount where ID_Discount = @temp_ID_discount)
			declare @temp_StateCom bit = (select State from dbo.Combo where ID_Combo = @ID_Combo)
			if(@temp_StateDis = 1)
			begin
				if (@temp_StateCom = 1)
				begin
					declare @temp_Price money = 
						(select unit_price from dbo.Combo where ID_Combo = @ID_Combo)
					declare @temp_Discont varchar(4) = 
						(select Discount from dbo.Discount where ID_Discount = @temp_ID_discount)
					declare @temp_discountLet varchar(4) = @temp_Discont
					set @temp_Discont = 1 - (CONVERT(float,LEFT(@temp_Discont,LEN(@temp_Discont)-1)) / 100)
					declare @temp_priceDiscount money = @temp_Price * @temp_Discont
					--insert Combo_Discount
					insert into Combo_Discount (ID_Combo,ID_Discount,price,dicount,Price_Dicount,Limit)
					values(@ID_Combo,@temp_ID_discount,@temp_Price,
							@temp_discountLet,FORMAT(@temp_priceDiscount,'##.#0'),@Limit)
					select * from dbo.Combo_Discount where ID_Combo = @ID_Combo
				end
				else
				begin
					print N'Invaild, @ID_Combo dose not exist!!!'
				end
			end
			else
			begin
				print N'Invaild, @ID_Discount dose not exist !!!'
			end
		end
		else
		begin
			print N'Invaid, not value (ID_Discount)!!!'
		end
	end
	else
	begin
		print N'Invaild, not value (ID_Combo) !!!'
	end
	end try
	begin catch
		print N'Invaild, update discount!!!'
	end catch
end
go
alter proc sp_Combo_Discount_update
@ID_Combo char(5),@ID_Discount char(2) null, @Limit smallint null
as
begin
	set nocount on
	begin try
	declare @temp_ID_discount char(8) = Concat_WS('_','KM',@ID_Discount,right(YEAR(getdate()),2))
	if exists (select * from dbo.Combo_Discount where ID_Combo = @ID_Combo)
	begin
		if exists (select * from dbo.Discount 
			where ID_Discount = @temp_ID_discount and State = 1 and ID_State = 'Spe')
		begin 
			declare @temp_dis char(8)
			declare @temp_limit smallint
			select @temp_dis=ID_Discount, @temp_limit = Limit 
				from dbo.Combo_Discount where ID_Combo = @ID_Combo
			if (@temp_dis != @temp_ID_discount)
			begin
				update Combo_Discount
				set ID_Discount = @temp_ID_discount
				where ID_Combo = @ID_Combo
			end
			update Discount
			set Quantity += @temp_limit
			where ID_Discount = @temp_ID_discount
			if (select Quantity from dbo.Discount where ID_Discount = @temp_ID_discount) > @Limit
			begin
				--update Combo_Discount
				update Combo_Discount
				set Limit = @Limit
				where ID_Combo = @ID_Combo
				--update Discount
				update Discount
				set Quantity -= @Limit
				where ID_Discount = @temp_ID_discount
				select ID_Discount, Quantity
				from dbo.Discount where ID_Discount = @temp_ID_discount
			end
			else
			begin
				rollback tran;
			end
			select * from dbo.Combo_Discount 
			where ID_Discount = @temp_ID_discount
		end
		else
		begin
			print N'Invaild, not value (ID_Discount)!!!'
		end
	end
	else
	begin
		print N'Invaild, not value (ID_Combo)!!!'
	end
	end try
	begin catch
		print N'Invaild, update discount!!!'
		update Combo_Discount
		set Limit = 0
		where ID_Combo = @ID_Combo
	end catch
end
go
alter trigger tr_Combo_Discount_insert
on Combo_discount
for insert
as
begin
	set nocount on
	declare @temp char(8)
	declare @temp_Limt smallint
	select top 1 @temp=ID_Discount, @temp_Limt=Limit from inserted
	if (select top 1 Quantity from dbo.Discount where ID_Discount = @temp) > @temp_Limt
	begin
		update Discount
		set Quantity = Quantity - @temp_Limt
		where ID_Discount = @temp
		print N'tr_Combo_Discount_insert: success'
	end
	else
	begin
		rollback;
		return;
	end
end
go
alter proc sp_Combo_Discount_deleteComDis
@ID_Combo char(5), @ID_Discount char(8)
as
begin
	if exists (select * from dbo.Combo_Discount where ID_Combo=@ID_Combo and ID_Discount=@ID_Discount)
	begin
		delete from dbo.Combo_Discount
		where ID_Combo=@ID_Combo and ID_Discount=@ID_Discount
		select * from dbo.Combo_Discount where ID_Combo=@ID_Combo
		print N'success'
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Combo_Discount_deleteAll
@ID_Combo char(5)
as
begin
	if exists (select * from dbo.Combo_Discount where ID_Combo=@ID_Combo)
	begin
		delete from dbo.Combo_Discount
		where ID_Combo=@ID_Combo
		print N'success'
	end
	else
	begin
		print N'Invaild, not value!!!'
		select ID_Combo, SUM(Quantity) as Total_Limit from dbo.Combo_Discount
		group by ID_Combo
	end
end
go 
alter function fn_SelectStateOffCombo
(@State bit)
returns table
as
return 
(
	select cb.ID_Combo,cb.ID_Food,cb.ID_Drink,
			case
				when f.State = 0 and dr.State = 0 then N'OFF: Combo(ALL)'
				when f.State = 0 and dr.State = 1 then N'OFF: Food(OFF)'
				When f.State = 1 and dr.State = 0 then N'OFF: Drink(OFF)'
			end as 'Result', N'Combo_Discount' +' ('+cb.ID_Combo+')'  as 'Disable'
	from dbo.Combo cb
	join dbo.Food f on cb.ID_Food = f.ID_Food
	join dbo.Drink dr on cb.ID_Drink = dr.ID_Drink 
	where cb.State = @State
)
go
alter trigger tr_Combo_Discount_StateOffComboAll
on Combo
after update
as
begin
	set nocount on
	declare @temp bit = (select top 1 State from inserted)
	if (@temp = 0)
	begin
		update Combo_Discount
		set State = 0
		from inserted i
		where Combo_Discount.ID_Combo = i.ID_Combo
		select * from dbo.fn_SelectStateOffCombo(@temp)
		return;
	end
end
go
alter function fn_SelectStateOffDiscount
(@State bit)
returns table
as
return 
(
	select ds.ID_Discount, cb.ID_Combo, 
				case
					when ds.State = 0 and cb.State = 0 then N'OFF: Combo_Discount(ALL)'
					when ds.State = 0 and cb.State = 1 then N'OFF: Discount(OFF)'
				end as 'Result'
	from dbo.Discount ds
	join dbo.Combo_Discount cbds on ds.ID_Discount = cbds.ID_Discount
	join dbo.Combo cb on cb.ID_Combo = cbds.ID_Combo
	where ds.State = @State
)
go
alter trigger tr_Combo_Discount_StateOffDiscountAll
on Discount
after update
as
begin
	declare @temp bit = (select top 1 State from inserted where ID_State = 'Spe')
	if (@temp = 0)
	begin
		update Combo_Discount
		set State = 0
		from inserted i
		where Combo_Discount.ID_Discount = i.ID_Discount
		select * from dbo.fn_SelectStateOffDiscount(@temp)
		return;
	end
end
go
alter proc [dbo].[sp_Combo_Discount_CheckStateOn]
@ID_Combo char(5), @ID_Discount char(8)
as
begin
	set nocount on
	if exists (select * from dbo.Combo_Discount where ID_Combo = @ID_Combo and ID_Discount = @ID_Discount)
	begin
		declare @temp_combo bit = (select c.State from dbo.Combo_Discount cd join dbo.Combo c
		on cd.ID_Combo = c.ID_Combo where cd.ID_Combo = @ID_Combo)
		declare @temp_discount bit = (select d.State from dbo.Combo_Discount cd join dbo.Discount d
		on cd.ID_Discount = d.ID_Discount where cd.ID_Discount = @ID_Discount)
		if (@temp_combo = 1 and @temp_discount = 1)
		begin
			update Combo_Discount
			set State = 1
			where ID_Combo = @ID_Combo and ID_Discount = @ID_Discount
			select * from dbo.Combo_Discount where State = 1
			print N'On: '+ @ID_Combo + '(Combo) and ' + @ID_Discount +'(Discount)'
		end
		else
		begin
			select cd.ID_Combo,c.State as 'State_Combo',cd.ID_Discount,
				   d.State as 'State_Discount',cd.State as 'State_Toal'
			from dbo.Combo_Discount cd join dbo.Combo c on cd.ID_Combo = c.ID_Combo
			join dbo.Discount d on cd.ID_Discount = d.ID_Discount 
			where cd.ID_Combo = @ID_Combo and cd.ID_Discount = @ID_Discount
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
--insert, update, delete Product-----------------------------------------------------------------------------------------------------
alter trigger tr_Product_insertFood
on Food
after insert, update
as
begin
	set nocount on
	if (select top 1 ID_Food from inserted) != '#data'
	begin
		merge into dbo.product as target
		using inserted as source
		on target.ID_Food=source.ID_Food
		when matched then update
		set
			target.Unit_Price = source.Unit_Price,
			target.State=source.State
		when not matched by target then
			insert (ID_Food,Unit_Price,State)
			values(source.ID_Food,source.Unit_Price,source.State);
	end
	print N'Update: Product(Food) success'
end
go
alter trigger tr_Product_insertDrink
on Drink 
after insert, update
as
begin
	set nocount on
	if (select top 1 ID_Drink from inserted) != '#data'
	begin
		merge into dbo.product as target
		using inserted as source
		on target.ID_Drink=source.ID_Drink
		when matched then update
		set
			target.Unit_Price = source.Unit_Price,
			target.State=source.State
		when not matched by target then
			insert (ID_Drink,Unit_Price,State)
			values(source.ID_Drink,source.Unit_Price,source.State);
		print N'Update: Product(Drink) success'
	end
end
go
--select product combo--------------------------------------------------------------------------------------------------------------------------------
create proc sp_Product_selectProductStateALL
as
begin
	set nocount on
	select * from dbo.Product
end
go
create proc sp_Product_selectProductStateExist
as
begin
	set nocount on
	select * from dbo.Product where State = 1
end
go
create proc sp_Product_selectProductStateNotExist
as
begin
	set nocount on
	select * from dbo.Product where State = 0
end
go 
create proc sp_Combo_selectComboStateALL
as
begin
	set nocount on
	select * from dbo.Combo
end
go
create proc sp_Combo_selectComboStateExist
as
begin
	set nocount on
	select * from dbo.Combo where State = 1
end
go
create proc sp_Combo_selectComboStateNotExist
as
begin
	set nocount on
	select * from dbo.Combo where State = 0
end
go
--select Card_Product_Account----------------------------------------------------------------------------------------------------------------------------------------------------
alter proc sp_Card_Product_Account_selectALL
as
begin
	select pa.ID_Account, case
							when p.ID_Drink = '#data' then p.ID_Food
							when p.ID_Food = '#data' then p.ID_Drink
						  end as 'Product', pa.Quantity, pa.Unit_Price, pa.state as 'State',
						  case
							when pa.CheckStateProduct = 0 then 'No'
							when pa.CheckStateProduct = 1 then 'Yes'
						  end as 'CheckStateProduct'
	from dbo.Card_Product_Account pa
	join dbo.Product p on pa.ID_Product = p.ID_Product
end
go
alter proc sp_Card_Product_Account_selectExist
as
begin
	select pa.ID_Account, case
							when p.ID_Drink = '#data' then p.ID_Food
							when p.ID_Food = '#data' then p.ID_Drink
						  end as 'Product', pa.Quantity, pa.Unit_Price,pa.state as 'State',
						  case
							when pa.CheckStateProduct = 0 then 'No'
							when pa.CheckStateProduct = 1 then 'Yes'
						  end as 'CheckStateProduct'
	from dbo.Card_Product_Account pa
	join dbo.Product p on pa.ID_Product = p.ID_Product
	where pa.State = 1 
end
go
alter proc sp_Card_Product_Account_selectNotExist
as
begin
	select pa.ID_Account, case
							when p.ID_Drink = '#data' then p.ID_Food
							when p.ID_Food = '#data' then p.ID_Drink
						  end as 'Product', pa.Quantity, pa.Unit_Price, pa.state as 'State',
						  case
							when pa.CheckStateProduct = 0 then 'No'
							when pa.CheckStateProduct = 1 then 'Yes'
						  end as 'CheckStateProduct'
	from dbo.Card_Product_Account pa
	join dbo.Product p on pa.ID_Product = p.ID_Product
	where pa.State = 0
end
go
alter proc sp_Card_Product_Account_selectExistAccount
@ID_Account char(5)
as
begin
	if exists (select * from dbo.Card_Product_Account where ID_Account = @ID_Account)
	begin
		select pa.ID_Account, case
								when p.ID_Drink = '#data' then p.ID_Food
								when p.ID_Food = '#data' then p.ID_Drink
							  end as 'Product', pa.Quantity, pa.Unit_Price,FORMAT(pa.date,'yyyy-MM-dd') as 'Date',
							  case
								when pa.CheckStateProduct = 0 then 'No'
								when pa.CheckStateProduct = 1 then 'Yes'
							  end as 'CheckStateProduct'
		from dbo.Card_Product_Account pa
		join dbo.Product p on pa.ID_Product = p.ID_Product
		where pa.State = 1 and pa.ID_Account = @ID_Account
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
--select Card_Combo_Account-------------------------------------------------------------------------------------------------------------------------------------------------------------------
create proc sp_Card_Combo_Account_selectExistAccount
@ID_Account char(5)
as
begin
if exists (select * from dbo.Card_Combo_Account where ID_Account = @ID_Account)
	begin
		select pa.ID_Account,p.ID_Combo, pa.Quantity, pa.Unit_Price,FORMAT(pa.date,'yyyy-MM-dd') as 'Date',
							  case
								when pa.CheckStateCombo = 0 then 'No'
								when pa.CheckStateCombo = 1 then 'Yes'
							  end as 'CheckStateCombo'
		from dbo.Card_Combo_Account pa
		join dbo.Combo p on pa.ID_ComBo = p.ID_Combo
		where pa.State = 1 and pa.ID_Account = @ID_Account
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Card_Combo_Account_selectExis
as
begin
	select ID_Account,ID_ComBo as 'Combo',Quantity,Unit_Price,State,
			case
				when CheckStateCombo = 1 then 'Yes'
				else 'No'
			end as 'CheckStateCombo'
	from dbo.Card_Combo_Account
	where State = 1
end
go
