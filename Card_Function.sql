use FoodService
go
--insert Category_State_Order-----------------------------------------------------------------------------------------------------
select * from dbo.Category_State_Order
go
insert into Category_State_Order (ID_State,Name_State)
values('Ban','Bank'),('Wai','Waiting'),('Suc', 'Success'),('Del','Delete')
go
--insert, update, delete Card_Product_Account---------------------------------------------------------------------------------------------------
alter function fn_selectProductAccountCart
(@ID_Product int)
returns table
as
return
(
	select pc.ID_Account, case
							when p.ID_Food = '#data' then p.ID_Drink
							when p.ID_Drink = '#data' then p.ID_Food
						  end as 'Product', pc.Unit_Price, pc.State ,N'Card_Product_Account' as 'Update_Price'
	from dbo.Card_Product_Account pc 
	join dbo.Product p on pc.ID_Product = p.ID_Product
	where p.ID_Product = @ID_Product
)
go
alter trigger tr_Card_Product_Account_updatePrice
on Product
after update
as
begin
	set nocount on
	declare @temp_Price money = (select top 1 Unit_Price from inserted)
	declare @temp_ID int = (select top 1 ID_Product from inserted )
	declare @temp_Card money = (select top 1 Unit_Price from dbo.Card_Product_Account where ID_Product = @temp_ID)
	if (@temp_Price != @temp_Card)
	begin
		update Card_Product_Account
		set Unit_Price = i.Unit_Price
		from inserted i
		where Card_Product_Account.ID_Product = i.ID_Product
		select * from dbo.fn_selectProductAccountCart(@temp_ID)
	end
	else
	begin
		return;
	end
end
go
alter proc sp_selectProductStateAccountCart
as
begin
	set nocount on;
	select pc.ID_Account, case
							when p.ID_Food = '#data' then p.ID_Drink
							when p.ID_Drink = '#data' then p.ID_Food
						  end as 'Product', pc.Unit_Price, pc.State as 'Card_State'
	from dbo.Card_Product_Account pc 
	join dbo.Product p on pc.ID_Product = p.ID_Product
	where pc.State = 1
end
go
alter trigger tr_Card_Product_Account_updateState
on Product
after update
as
begin
	set nocount on;
	declare @temp_State bit = (select top 1 State from inserted)
	declare @temp_ID int = (select top 1 ID_Product from inserted)
	declare @temp_card_state bit = (select top 1 State from dbo.Card_Product_Account where ID_Product = @temp_ID)
	if (@temp_State != @temp_card_state)
	begin
		update Card_Product_Account
		set State = i.State
		from inserted i
		where Card_Product_Account.ID_Product = i.ID_Product
		exec sp_selectProductStateAccountCart
	end
	else
	begin
		return;
	end
end
go
alter proc sp_Card_Product_Account_insert
@ID_Account char(5), @Product char(5), @Quantity smallint, @note nvarchar(50)
as
begin
	begin try
	declare @temp_count smallint
	declare @temp_ID_Product int
	declare @temp_state bit
	declare @temp_price money
	if exists (select * from dbo.Account where ID_Account = @ID_Account)
	begin
		select @temp_count = COUNT (*), @temp_ID_Product = pr.ID_Product,
				@temp_state = pr.State, @temp_price = pr.Unit_Price
		from dbo.Product pr 
		join dbo.Food f on pr.ID_Food = f.ID_Food 
		join dbo.drink dr on pr.ID_Drink = dr.ID_Drink
		where f.ID_Food = @Product or dr.ID_Drink = @Product
		group by pr.ID_Product, pr.State, pr.Unit_Price
		if (@temp_count = 1)
		begin
			if (@temp_state = 1)
			begin
				insert into Card_Product_Account (ID_Account, ID_Product,Quantity,Unit_Price,Note)
				values(@ID_Account, @temp_ID_Product, @Quantity, @temp_price, isnull(@note,'#data'))
				select ID_Account,@Product as 'Product',Quantity, Unit_Price,
				FORMAT(Date,'yy-MM-dd HH:mm tt') as 'Date' ,Note, CheckStateProduct
				from dbo.Card_Product_Account 
				where ID_Account = @ID_Account and ID_Product = @temp_ID_Product
			end
			else
			begin
				print N'Invaild, Product dose not exist (2)!!!'
			end
		end
		else
		begin
			print N'Invaild, Product does not exist (1)!!!'
		end
	end
	else
	begin
		print N'Invaild, ID_Account does not exist!!!'
	end
	end try
	begin catch
		print N'The product existed before'
	end catch
end
go
alter proc sp_Card_Product_Account_updateQuantity
@ID_Account char(5),@Product char(5), @Quantity smallint
as
begin
	declare @temp_ID int
	select @temp_ID = pr.ID_Product
	from dbo.Product pr 
	join dbo.Food f on pr.ID_Food = f.ID_Food 
	join dbo.drink dr on pr.ID_Drink = dr.ID_Drink
	where f.ID_Food = @Product or dr.ID_Drink = @Product
	if exists (select * from dbo.Card_Product_Account where ID_Account = @ID_Account and ID_Product = @temp_ID)
	begin
		declare @temp_quantity smallint =  
			(select Quantity from dbo.Card_Product_Account where ID_Account = @ID_Account and ID_Product = @temp_ID)
		if (@Quantity > 0)
		begin
			if (@Quantity != @temp_quantity)
			begin
				update Card_Product_Account
				set Quantity = @Quantity
				where ID_Account = @ID_Account and ID_Product = @temp_ID
				select cp.ID_Account, @Product as 'Product', Quantity
				from dbo.Card_Product_Account cp
				join Product p on cp.ID_Product = p.ID_Product
				where cp.ID_Account = @ID_Account and cp.ID_Product = @temp_ID
			end
			else
			begin
				select cp.ID_Account, @Product as 'ID_Product', Quantity
				from dbo.Card_Product_Account cp
				join Product p on cp.ID_Product = p.ID_Product
				where cp.ID_Account = @ID_Account and cp.ID_Product = @temp_ID
			end
		end
		else
		begin
			print N'Invaild, @Quantity > 0 !!!'
		end
	end
	else
	begin
		print N'Invaild, not value !!!'
	end
end
go
alter proc sp_Card_Product_Account_deleteAccPro
@ID_Account char(5), @Product char(5)
as
begin
	declare @temp_ID_Product int
	select @temp_ID_Product = pr.ID_Product
	from dbo.Product pr 
	join dbo.Food f on pr.ID_Food = f.ID_Food 
	join dbo.drink dr on pr.ID_Drink = dr.ID_Drink
	where f.ID_Food = @Product or dr.ID_Drink = @Product
	if exists (select * from dbo.Card_Product_Account 
		where ID_Account = @ID_Account and ID_Product = @temp_ID_Product)
	begin
		delete from dbo.Card_Product_Account
		where ID_Account = @ID_Account and ID_Product = @temp_ID_Product
		print N'success'
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Card_Product_Account_deleteCheckProduct
@ID_Account char(5)
as
begin
	set nocount on
	if exists (select * from dbo.Card_Product_Account where ID_Account = @ID_Account)
	begin
		delete from dbo.Card_Product_Account
		where ID_Account = @ID_Account and CheckStateProduct = 1
		print N'success(Product)'
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Card_Product_Account_chooseProductYesNo
@ID_Account char(5), @Product int
as
begin
	if exists (select * from dbo.Card_Product_Account where ID_Account = @ID_Account and ID_Product = @Product)
	begin
		declare @temp1 bit = (select State from dbo.Card_Product_Account
				where ID_Account = @ID_Account and ID_Product = @Product)
		declare @temp2 bit = (select CheckStateProduct from dbo.Card_Product_Account
				where ID_Account = @ID_Account and ID_Product = @Product)
		if (@temp1 = 1 and @temp2 = 0)
		begin
			update Card_Product_Account
			set CheckStateProduct = 1
			where ID_Account = @ID_Account and ID_Product = @Product
			exec sp_Card_Product_Account_selectExistAccount @ID_Account
		end
		else if (@temp1 = 1 and @temp2 = 1)
		begin
			update Card_Product_Account
			set CheckStateProduct = 0
			where ID_Account = @ID_Account and ID_Product = @Product
			exec sp_Card_Product_Account_selectExistAccount @ID_Account
		end
		else if (@temp1 = 0)
		begin
			print N'Invaild, The product does not exist !!!'
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
--insert, update, delete Card_Combo_Account----------------------------------------------------------------------------------------------------------------------------
alter proc sp_Card_Combo_Account_insert
@ID_Account char(5), @ID_Combo char(5), @Quantity smallint, @note nvarchar(50)
as
begin
	begin try
	if exists (select * from dbo.Account where ID_Account = @ID_Account)
	begin
		declare @temp_PriceDis money
		declare @temp_state bit
		declare @temp_price money
		declare @temp_state_combo bit
		declare @temp_price_combo money
		select @temp_PriceDis =Price_Dicount, @temp_state =State, @temp_price = Price
		from dbo.Combo_Discount where ID_Combo = @ID_Combo
		select @temp_state_combo = State, @temp_price_combo = Unit_Price
		from dbo.Combo where ID_Combo = @ID_Combo
		if not exists(select * from dbo.Card_Combo_Account where ID_Account = @ID_Account and ID_ComBo = @ID_Combo)
		begin
			if exists (select * from dbo.Combo_Discount where ID_Combo = @ID_Combo)
			begin
				if (@temp_state = 1)
				begin
					insert into dbo.Card_Combo_Account(ID_Account,ID_ComBo,Quantity,Unit_Price,Note)
					values(@ID_Account,@ID_Combo,@Quantity,@temp_PriceDis,isnull(@note,'#data'))
					select ID_Account,ID_Combo, Quantity, Unit_Price, 
					FORMAT(Date,'yy-MM-dd HH:mm tt') as 'Date',Note,CheckStateCombo
					from dbo.Card_Combo_Account
					where ID_Account = @ID_Account and ID_Combo = @ID_Combo
				end
				else
				begin
					print N'Invaild, The combo does not exist!!! (2)'
				end
			end
			else if exists (select * from dbo.Combo where ID_Combo = @ID_Combo)
			begin
				if (@temp_state_combo = 1)
				begin
					insert into dbo.Card_Combo_Account(ID_Account,ID_ComBo,Quantity,Unit_Price,Note)
					values(@ID_Account,@ID_Combo,@Quantity,@temp_price_combo,isnull(@note,'#data'))
					select ID_Account,ID_Combo, Quantity, Unit_Price,
					FORMAT(Date,'yy-MM-dd HH:mm tt') as 'Date',Note,CheckStateCombo
					from dbo.Card_Combo_Account
					where ID_Account = @ID_Account and ID_Combo = @ID_Combo
				end
				else
				begin
					print N'Invaild, The combo does not exist!!! (2)'
				end
			end
		end
		else
		begin
			print N'The product existed before'
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
	end try
	begin catch
		print N'Invaild, update Discount_Combo'
	end catch
end
go
create trigger tr_Card_Combo_Account_insert
on Card_Combo_Account
for insert
as
begin
	set nocount on
	declare @temp_combo char(5) = (select top 1 ID_ComBo from inserted)
	declare @temp_quantity smallint = (select top 1 Quantity from inserted)
	if (select Limit from dbo.Combo_Discount where ID_Combo = @temp_combo) >= @temp_quantity
	begin
		update Combo_Discount
		set Limit -= @temp_quantity
		where ID_Combo = @temp_combo
		print N'tr_Card_Combo_Account_insert: success'
	end
	else
	begin
		rollback tran;
	end
end
go
create function fn_selectComboPriceAccountCart
(@ID_Combo char(5))
returns table
as
return
(
	select ca.ID_Account, ca.ID_ComBo ,ca.Unit_Price, ca.State ,N'Card_Combo_Account' as 'Update_Price'
	from dbo.Card_Combo_Account ca 
	join dbo.Combo c on ca.ID_ComBo = c.ID_Combo
	where ca.ID_ComBo = @ID_Combo
)
go
alter trigger tr_Card_Combo_Account_updatePrice
on Combo
after update
as
begin
	set nocount on;
	declare @temp_ID char(5) = (select top 1 ID_Combo from inserted)
	if exists (select * from dbo.Card_Combo_Account where ID_Account = @temp_ID)
	begin
		declare @temp_price money = (select top 1 Unit_Price from inserted)
		declare @temp_combodis char(5) = (select top 1 ID_Combo from dbo.Combo_Discount where ID_Combo = @temp_ID)
		if (select top 1 ID_Combo from dbo.Combo_Discount where ID_Combo = @temp_ID) = @temp_ID
		begin
			update Combo_Discount
			set Price = @temp_price,
				Price_Dicount = Dicount * @temp_price
			where ID_Combo = @temp_ID
		end
		if (select top 1 ID_Combo from dbo.Card_Combo_Account where ID_ComBo = @temp_combodis) = @temp_combodis
		begin
			update Card_Combo_Account
			set Unit_Price = Combo_Discount.Price_Dicount
			from Combo_Discount
			where Card_Combo_Account.ID_ComBo = Combo_Discount.ID_Combo
			select * from dbo.fn_selectComboPriceAccountCart(@temp_ID)
		end
		else if (select top 1 ID_Combo from dbo.Card_Combo_Account where ID_Combo = @temp_ID) = @temp_ID
		begin
			update Card_Combo_Account
			set Unit_Price = @temp_price
			where ID_ComBo = @temp_ID
			select * from dbo.fn_selectComboPriceAccountCart(@temp_ID)
		end
		else
		begin
			return;
		end
	end
end
go
create proc sp_selectComboStateAccountCart
as
begin
	set nocount on;
	select pc.ID_Account, pc.ID_ComBo, pc.Unit_Price, pc.State as 'Card_State'
	from dbo.Card_Combo_Account pc 
	join dbo.Combo p on pc.ID_ComBo = p.ID_Combo
	where pc.State = 1
end
go
alter trigger tr_Card_Combo_Account_updateState
on Combo
after update
as
begin
	set nocount on;
	declare @temp_State bit = (select top 1 State from inserted)
	declare @temp_ID char(5) = (select top 1 ID_Combo from inserted)
	declare @temp_card_state bit = (select top 1 State from dbo.Card_Combo_Account where ID_ComBo = @temp_ID)
	if (@temp_State != @temp_card_state)
	begin
		update Card_Combo_Account
		set State = i.State
		from inserted i
		where Card_Combo_Account.ID_Combo = i.ID_Combo
		exec sp_selectComboStateAccountCart
	end
	else
	begin
		return;
	end
end
go
alter proc sp_Card_Combo_Account_updateQuantity
@ID_Account char(5),@ID_Combo char(5), @Quantity smallint
as
begin
	if exists (select * from dbo.Card_Combo_Account 
		where ID_Account = @ID_Account and ID_ComBo = @ID_Combo)
	begin
		declare @temp_quantity smallint =  
			(select Quantity from dbo.Card_Combo_Account 
				where ID_Account = @ID_Account and ID_ComBo = @ID_Combo)
		if (@Quantity > 0)
		begin
			update Combo_Discount
			set Limit += @temp_quantity
			where ID_Combo = @ID_Combo 
			if (select Limit from dbo.Combo_Discount where ID_Combo = @ID_Combo) >= @Quantity
			begin
				--update Card_Combo_Account
				update Card_Combo_Account
				set Quantity = @Quantity
				where ID_Account = @ID_Account and ID_ComBo = @ID_Combo
				-- update Combo_Discount
				update Combo_Discount
				set Limit -= @Quantity
				where ID_Combo = @ID_Combo
				--select Card_Combo_Account
				select ca.ID_Account, ca.ID_ComBo, Quantity
				from dbo.Card_Combo_Account ca
				where ca.ID_Account = @ID_Account and ca.ID_ComBo = @ID_Combo
			end
			else
			begin
				--update Combo_Discount 
				update Combo_Discount
				set Limit = @temp_quantity
				where ID_Combo = @ID_Combo
				--select Card_Combo_Account
				select ca.ID_Account, ca.ID_ComBo, Quantity
				from dbo.Card_Combo_Account ca
				where ca.ID_Account = @ID_Account and ca.ID_ComBo = @ID_Combo
			end
		end
		else
		begin
			print N'Invaild, @Quantity > 0 !!!'
		end
	end
	else
	begin
		print N'Invaild, not value !!!'
	end
end
go
create proc sp_Card_Combo_Account_deleteAccCombo
@ID_Account char(5), @ID_Combo char(5)
as
begin
	if exists (select * from dbo.Card_Combo_Account 
					where ID_Account = @ID_Account and ID_ComBo = @ID_Combo)
	begin
		delete from Card_Combo_Account 
		where ID_Account = @ID_Account and ID_ComBo = @ID_Combo
		print N'success'
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Card_Combo_Account_deleteCheckCombo
@ID_Account char(5)
as
begin
	set nocount on
	if exists (select * from dbo.Card_Combo_Account where ID_Account = @ID_Account)
	begin
		delete from dbo.Card_Combo_Account
		where ID_Account = @ID_Account and CheckStateCombo = 1
		print N'success(Combo)'
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Card_Combo_Account_chooseCombotYesNo
@ID_Account char(5), @ID_Combo char(5)
as
begin
	if exists (select * from dbo.Card_Combo_Account 
		where ID_Account = @ID_Account and ID_ComBo = @ID_Combo)
	begin
		declare @temp1 bit = (select State from dbo.Card_Combo_Account
				where ID_Account = @ID_Account and ID_ComBo = @ID_Combo)
		declare @temp2 bit = (select CheckStateCombo from dbo.Card_Combo_Account
				where ID_Account = @ID_Account and ID_ComBo = @ID_Combo)
		if (@temp1 = 1 and @temp2 = 0)
		begin
			update Card_Combo_Account
			set CheckStateCombo = 1
			where ID_Account = @ID_Account and ID_ComBo = @ID_Combo
			exec sp_Card_Combo_Account_selectExistAccount @ID_Account
		end
		else if (@temp1 = 1 and @temp2 = 1)
		begin
			update Card_Combo_Account
			set CheckStateCombo = 0
			where ID_Account = @ID_Account and ID_ComBo = @ID_Combo
			exec sp_Card_Combo_Account_selectExistAccount @ID_Account
		end
		else if (@temp1 = 0)
		begin
			print N'Invaild, The product does not exist !!!'
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
--insert, update, delete Card_Bank------------------------------------------------------------------------------------------------------------------------------------------------------------
alter proc sp_Card_Bank_insert
@ID_Bank varchar(5), @Name_Bank nvarchar(100), @Link_Bank varchar(100)
as
begin
	if not exists (select * from dbo.Card_Bank where ID_Bank = @ID_Bank)
	begin
		insert into dbo.Card_Bank(ID_Bank,Name_Bank,Link_Bank)
		values(UPPER(@ID_Bank),@Name_Bank,isnull(@Link_Bank,'#data'))
		select * from dbo.Card_Bank where ID_Bank = @ID_Bank
	end
	else
	begin
		print N'Invaild, existed!!!'
	end
end
go
alter proc sp_Card_Bank_update
@ID_Bank varchar(5), @Name_Bank nvarchar(100) null, @Link_Bank varchar(100) null
as
begin
	declare @temp_name nvarchar(100)
	declare @temp_link nvarchar(100)
	select @temp_name = Name_Bank, @temp_link = Link_Bank
	from dbo.Card_Bank where ID_Bank = @ID_Bank
	if exists (select * from dbo.Card_Bank where ID_Bank = @ID_Bank)
	begin
		if (@Name_Bank != '#data')
		begin
			if(@Name_Bank != @temp_name)
			begin
				update Card_Bank
				set Name_Bank = @Name_Bank
				where ID_Bank = @ID_Bank
			end
			if(@Link_Bank != @temp_link)
			begin
				update Card_Bank
				set Link_Bank = @Link_Bank
				where ID_Bank = @ID_Bank
			end
				select * from dbo.Card_Bank where ID_Bank = @ID_Bank
		end
		else
		begin
			print N'Invaild, #data!!!'
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Card_Bank_delete
@ID_Bank varchar(5)
as
begin
	if (@ID_Bank != '##')
	begin
		if exists (select * from dbo.Card_Bank where ID_Bank = @ID_Bank)
		begin
			delete from dbo.Card_Bank
			where ID_Bank = @ID_Bank
			print N'success'
		end
		else
		begin
			print N'Invaild, not value!!!'
		end
		end
	else
	begin
		print N'Invaild, ##'
	end
end
go
create proc sp_Card_Bank_selectALL
as
begin
	select * from dbo.Card_Bank where ID_Bank != '##' 
end
go
--insert, update, delete Card_Order----------------------------------------------------------------------------------------------------------------------------------------------
alter function fn_Card_Combo_Product_Account_selectInf
(@ID_Account char(5),@number char(1))
returns table
as
return
(
	select ID_Account ,ID_ComBo as 'Product', Quantity,Unit_Price from dbo.Card_Combo_Account
	where State = 1 and ID_Account = @ID_Account and CheckStateCombo like '[^' + @number + ']'
	union
	select ID_Account ,case
			when p.ID_Drink = '#data' then p.ID_Food
			when p.ID_Food = '#data' then p.ID_Drink
			end, pa.Quantity,pa.Unit_Price
	from dbo.Card_Product_Account pa
	join dbo.Product p on pa.ID_Product = p.ID_Product
	where pa.State = 1 and pa.ID_Account = @ID_Account and pa.CheckStateProduct like '[^' + @number + ']'
)
go
alter proc sp_Symbol_Order_Account
@ID_Account char(5)
as
begin
	declare @temp smallint
	select @temp = sum(quantity) from dbo.fn_Card_Combo_Product_Account_selectInf(@ID_Account,2)
	select @temp as 'Toltal_Quantity'
end
go
alter proc sp_Select_Order_Account
@ID_Account char(5)
as
begin
	declare @temp bit
	if exists (select * from dbo.fn_Card_Combo_Product_Account_selectInf(@ID_Account,0))
	begin
		select @temp=COUNT(*) 
		from fn_Card_Combo_Product_Account_selectInf(@ID_Account,0) as cc
		join dbo.Account_Address aa on cc.ID_Account = aa.ID_Account
		if (@temp = 1)
		begin
			if exists (select * from dbo.fn_Card_Combo_Product_Account_selectInf(@ID_Account,0))
			begin
				select Product,Quantity,Unit_Price 
				from dbo.fn_Card_Combo_Product_Account_selectInf(@ID_Account,0)
				select ID_Account, SUM(Quantity) as 'Toltal_Quantity', SUM(Unit_Price * Quantity) as 'Total_Price'
				from dbo.fn_Card_Combo_Product_Account_selectInf(@ID_Account,0)
				group by ID_Account
			end
			else
			begin
				print N'Invaild, not value!!!'
			end
		end
		else
		begin
			print N'Invaild, no address, please add address account !!!'
		end
		end
	else
	begin
		print N'Invaild, not product!!!'
	end
end
go
alter proc sp_Card_Order_insert
@ID_Account char(5)
as
begin
	set nocount on
	if exists (select * from dbo.Account where ID_Account = @ID_Account)
	begin
		declare @temp_quantity smallint
		declare @temp_Price money
		declare @temp_Number smallint
		select @temp_quantity=sum(Quantity),@temp_Price=sum(Unit_Price * Quantity)
		from dbo.fn_Card_Combo_Product_Account_selectInf(@ID_Account,0)
		declare @temp_Order char(5) = LEFT(NEWID(),5)
		declare @temp_address nvarchar(max) = 
			(select CONCAT_WS(', ',CONCAT_WS(' ',aa.Number,aa.Street),aa.District,aa.City) as 'Address'
				from dbo.Account_Address aa where ID_Account = @ID_Account and Choose = 1)
		--insert Card_Order
		declare @temp_count int
		select @temp_count=COUNT(*) from dbo.Card_Order where ID_Account = @ID_Account
		insert into Card_Order(ID_Order,ID_Account,Total_Quantity,Total_Sum,State_Order,rank,Address)
		values(@temp_Order,@ID_Account,@temp_quantity,@temp_Price,'Ban',@temp_count + 1,@temp_address)
		--insert Card_Order_Detail
		insert into dbo.Card_Order_Detail(ID_Order,Product,Quantity,Unit_Price, State_Order)
		select @temp_Order, Product,Quantity,Unit_Price,'Ban'
		from dbo.fn_Card_Combo_Product_Account_selectInf(@ID_Account,0)
		--delete Card_Product_Account
		exec sp_Card_Product_Account_deleteCheckProduct @ID_Account
		--delete Card_Combo_Account
		exec sp_Card_Combo_Account_deleteCheckCombo @ID_Account
		--insert card_order
		select * from dbo.fn_selectOrderAddrss(@temp_Order)
	end
end
go
create proc sp_Card_Order_selectALL
as
begin
	select * from dbo.Card_Order
	order by Rank
end
go
alter proc sp_Card_Order_selectAccount
@ID_Account char(5)
as
begin
	if exists (select * from dbo.Card_Order where ID_Account = @ID_Account)
	begin
		select * from dbo.Card_Order
		where ID_Account = @ID_Account
		order by Rank
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Card_Order_StateOrderAdmin
@ID_Order char(5),@Success bit null, @Delete bit null
as
begin
	set nocount on
	if exists (select * from dbo.Card_Order where State_Order = 'Wai' and ID_Order = @ID_Order)
	begin
		set @Success = ISNULL(@Success,'0')
		set @Delete = ISNULL(@Delete,'0')
		if (@Success = 1 and @Delete = 1)
		begin
			update Card_Order
			set State_Order = 'Wai'
			where ID_Order = @ID_Order
		end
		else if (@Success = 1)
		begin
			update Card_Order
			set State_Order = 'Suc'
			where ID_Order = @ID_Order
			--update Card_Order_Discount
			update Card_Order_Discount
			set State = 1, Suc_Del = 1
			where ID_Order = @ID_Order
		end
		else if (@Delete = 1)
		begin
			update Card_Order
			set State_Order = 'Del'
			where ID_Order = @ID_Order
			--update Card_Order_Discount
			update Card_Order_Discount
			set State = 1, Suc_Del = 0
			where ID_Order = @ID_Order
		end
		else if (@Success = 0 and @Delete = 0)
		begin
			update Card_Order
			set State_Order = 'Wai'
			where ID_Order = @ID_Order
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter function fn_selectStateWai
(@ID char(3))
returns table
as
return
(
	select co.ID_Order, al.UserName, 'Success' as 'State_Suc',
	'Delete' as 'State_Del', FORMAT(co.Date,'HH:mm tt') as 'Date', Date as 'DD'
	from dbo.Card_Order co
	join dbo.Account_login al on co.ID_Account = al.ID_Login
	where co.State_Order = @ID
)
go
alter trigger tr_Card_Order_updateWai
on Card_Order
after update
as
begin
	set nocount on
	if (select State_Order from inserted) = 'Wai'
	begin
		select ID_Order,UserName,State_Suc,State_Del,Date
		from dbo.fn_selectStateWai('Wai')
		order by DD desc
		print N'Card_Order_updateWai: success'
	end
end
go
--insert, update, delete Card_Order_Bank-----------------------------------------------------------------------------------------------------------------------------------------------
alter trigger tr_Card_Order_Bank_insert
on Card_Order
after insert
as
begin
	declare @temp_order char(5) = (select top 1 ID_Order from inserted)
	insert into dbo.Card_Order_Bank(ID_Order,ID_Bank,Admin_Login,Total_Price)
	values(@temp_order,'##','#data',0)
	print N'Card_Order_Bank_insert: success'
	return;
end
go
create function fn_selectAccountOrderBankAdminPrice
(@ID_Order char(5))
returns table
as
return
(
	select cb.ID_Bank as 'Bank_Admin',cb.Name_Bank,ai.Account_Number,
			co.Total_Sum as 'Total_Price',co.ID_Order as 'Note'
	from dbo.Card_Order_Bank cob
	join dbo.Admin_Information ai on cob.Admin_Login = ai.ID_Login
	join dbo.Card_Order co on cob.ID_Order=co.ID_Order
	join dbo.Card_Bank cb on cb.Name_Bank = ai.Name_Bank
	where co.ID_Order = @ID_Order
)
go
alter proc sp_Card_Order_Bank_updateBankAndSelectAdminAccount
@ID_Account char(5), @ID_Bank varchar(5)
as
begin
	if exists (select * from dbo.Card_Order where ID_Account = @ID_Account)
	begin
		declare @temp_rank_max int
			select @temp_rank_max=MAX(RANK) from dbo.Card_Order where ID_Account = @ID_Account
		declare @temp_ID_Order char(5)
			select @temp_ID_Order=ID_Order from dbo.Card_Order 
			where ID_Account = @ID_Account and RANK = @temp_rank_max 
		if exists (select * from Card_Bank where ID_Bank = @ID_Bank)
		begin
			update Card_Order_Bank
			set ID_Bank = @ID_Bank,
				Admin_Login = 'AC001'
			where ID_Order = @temp_ID_Order
			select * from dbo.fn_selectAccountOrderBankAdminPrice(@temp_ID_Order)
		end
		else
		begin
			print N'Invaild, The Bank does not exist!!!'
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Card_Order_Bank_priceCheckAndPayPrice
@ID_Order char(5),@Price money
as
begin
	set nocount on
	if exists (select * from dbo.Card_Order_Bank where ID_Order = @ID_Order and State = 0)
	begin
		declare @temp_price money
		select @temp_price=Total_Sum from dbo.Card_Order where ID_Order = @ID_Order
		if (@temp_price = @Price)
		begin
			--update Card_Order_Bank
			update Card_Order_Bank
			set Total_Price = @Price,
				State = 1
			where ID_Order = @ID_Order
			--update Card_Order (State_Order)
			update Card_Order
			set State_Order = 'Wai'
			where ID_Order = @ID_Order
			print N'Success!!!!!!'
		end
		else if (@Price != @temp_price)
		begin
			print N'Invaild'
		end
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
--update Card_Order_Detail-------------------------------------------------------------------------------------------------------------------------------------------
alter trigger tr_Card_Order_Detail_updateSateOrder
on Card_Order
after update
as
begin
	set nocount on
	declare @temp_state char(3) = (select top 1 State_Order from inserted)
	declare @temp_ID char(5) = (select top 1 ID_Order from inserted)
	if (@temp_state = 'Suc')
	begin
		-- update state_card_detail
		update Card_Order_Detail
		set State_Order = 'Suc'
		from inserted i
		where Card_Order_Detail.ID_Order = i.ID_Order
		print N'Card_Order_Detail_updateSateOrder: success (Suc)'
		-- update Units_On_Order 
		exec sp_cursor_Units_On_Order_FoodCardDetail @temp_ID
	end
	else if (@temp_state = 'Del')
	begin
		update Card_Order_Detail
		set State_Order = 'Del'
		from inserted i
		where Card_Order_Detail.ID_Order = i.ID_Order
		print N'Card_Order_Detail_updateSateOrder: success (Del)'
	end
end
go
create proc sp_Card_Order_Detail_selectOrder
@ID_Order char(5)
as
begin
	select * from dbo.Card_Order_Detail
	where ID_Order = @ID_Order
end
go
--insert, update Card_Order_Comment--------------------------------------------------------------------------------------------------------------------------------------
alter trigger tr_Card_Order_Comment_insert
on Card_Order
after update
as
begin
	set nocount on
	declare @temp char(3) = (select top 1 State_Order from inserted)
	declare @temp_Order char(5) = (select top 1 ID_Order from inserted)
	if (@temp = 'Suc')
	begin
		insert into dbo.Card_Order_Comment(ID_Order_Comment)
		values(@temp_Order)
		print N'Card_Order_Comment_insert: success'
	end
	else
	begin
		return;
	end
end
go
alter proc sp_Card_Order_Comment_update
@ID_Order_Comment char(5), @Des nvarchar(300) null
as
begin
	set nocount on
	if exists (select * from dbo.Card_Order_Comment where ID_Order_Comment = @ID_Order_Comment)
	begin
		declare @temp nvarchar(300) 
		select @temp = Description from dbo.Card_Order_Comment 
		where ID_Order_Comment = @ID_Order_Comment
		if (@Des != @temp)
		begin
			update Card_Order_Comment
			set Description = @Des
			where ID_Order_Comment = @ID_Order_Comment
		end
		if (@Des = ' ')
		begin
			update Card_Order_Comment
			set Description = '#data'
			where ID_Order_Comment = @ID_Order_Comment
		end
			select * from dbo.Card_Order_Comment 
			where ID_Order_Comment = @ID_Order_Comment
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
--update (Units_On_Order) food and Drink----------------------------------------------------------------------------------------------------------------------------
alter proc sp_cursor_Units_On_Order_FoodCardDetail
@ID_Order char(5)
as
begin
	set nocount on
	declare cur_update_stateFoodUnitsOrder cursor for
		select Product,Quantity from dbo.Card_Order_Detail where ID_Order = @ID_Order
	open cur_update_stateFoodUnitsOrder
	declare @Product char(5), @Quantity smallint
	fetch next from cur_update_stateFoodUnitsOrder into @Product,@Quantity	
	while @@FETCH_STATUS = 0
	begin
		if (@Product like 'FO%')
		begin
			update Food
			set Units_On_Order += @Quantity
			where ID_Food = @Product
		end
		else if (@Product like 'DR%')
		begin
			update Drink
			set Units_On_Order += @Quantity
			where ID_Drink = @Product
		end
		else if (@Product like 'CBO%')
		begin
			update Combo
			set Units_On_Order += @Quantity
			where ID_Combo = @Product
		end
		fetch next from cur_update_stateFoodUnitsOrder into @Product,@Quantity	
	end
	close cur_update_stateFoodUnitsOrder
	deallocate cur_update_stateFoodUnitsOrder
end
go
--inser, update, delete Card_Order_Discount-----------------------------------------------------------------------------------------------------------------------------
alter proc sp_Card_Order_Discount_update
@ID_Order char(5), @ID_Discount char(2)
as
begin
	set nocount on
	declare @temp_ID_discount char(8) = Concat_WS('_','KM',upper(@ID_Discount),right(YEAR(getdate()),2))
	if exists (select * from dbo.Card_Order_Discount where ID_Order = @ID_Order)
	begin
		if exists (select * from dbo.Discount where ID_Discount = @temp_ID_discount and ID_State = 'Nor' and state = 1)
		begin
			declare @temp_1 char(8) = 
				(select ID_Discount from dbo.Card_Order_Discount where ID_Order = @ID_Order)
			declare @temp2 varchar(4) = 
				(select Discount from dbo.Discount where ID_Discount = @temp_ID_discount)
			set @temp2 = 1 - (convert(float,left(@temp2,len(@temp2)-1)) / 100)
			if (@temp_1 != @temp_ID_discount)
			begin
				-- update Price
				update Card_Order
				set Total_Sum = Total_Sum / i.Discount
				from Card_Order_Discount i
				where Card_Order.ID_Order = i.ID_Order and i.ID_Order = @ID_Order
				--update Card_Order_Discount
				update Card_Order_Discount
				set ID_Discount = @temp_ID_discount,
					Discount = @temp2
				where ID_Order = @ID_Order
				--update price Card_Order
				declare @temp3 float = 
					(select Discount from dbo.Card_Order_Discount where ID_Order = @ID_Order)
				update Card_Order
				set Total_Sum = Total_Sum * @temp3
				where ID_Order = @ID_Order
				--select Order
				select * from dbo.fn_selectOrderAddrss(@ID_Order)
			end
		end
		else
		begin
			print N'Invaild, not value (@ID_Discount)!!!'
		end
	end
	else
	begin
		print N'Invaild, not value (@ID_Order)!!!'
	end
end
go
alter trigger tr_Card_Order_Discount_updateQuantity
on Card_Order_Discount
after update
as
begin
	set nocount on
	declare @temp_State bit = (select top 1 State from inserted)
	if (@temp_State = 1)
	begin
		update Discount
		set Quantity -= 1
		from inserted i 
		where Discount.ID_Discount = i.ID_Discount
		print N'tr_Card_Order_Discount_updateQuantity: success'
	end
end
go
alter proc sp_Card_Order_Discount_insert
@ID_Order char(5) , @ID_Discount char(2) null
as
begin
	declare @temp_ID_discount char(8) = Concat_WS('_','KM',upper(@ID_Discount),right(YEAR(getdate()),2))
	if (select top 1 State from dbo.Discount 
			where ID_Discount = @temp_ID_discount and ID_State = 'Nor') = 1
	begin
		if (select top 1 quantity from dbo.Discount where ID_Discount = @temp_ID_discount) > 1
		begin
			declare @temp_dis varchar(4)
			select @temp_dis = Discount from dbo.Discount where ID_Discount = @temp_ID_discount
			set @temp_dis = 1 - (CONVERT(float,LEFT(@temp_dis,LEN(@temp_dis)-1)) / 100)
			insert into Card_Order_Discount(ID_Order,ID_Discount,Discount)
			values (@ID_Order,@temp_ID_discount,@temp_dis)
			print N'Card_Order_Discount_insert: success'
		end
		else
		begin
			print N'Inavild, Total_Discount > 0'
		end
	end
	else
	begin
		print N'Invaild, not value (Discount)!!!'
	end
end
go
alter trigger tr_Card_Order_Discount_updatePriceDicount
on Card_Order_Discount
after insert
as
begin
	set nocount on
	declare @temp char(5) = (select top 1 ID_Order from inserted) 
	update card_Order
	set Total_Sum = Total_Sum * i.Discount
	from inserted i
	where card_Order.ID_Order = i.ID_Order
	select * from dbo.fn_selectOrderAddrss(@temp)
	print N'tr_Card_Order_Discount_updatePriceDicount: success'
end
go
alter proc sp_Card_Order_Discount_delete
@ID_Order char(5)
as
begin
	set nocount on
	if exists(select * from dbo.Card_Order_Discount where ID_Order = @ID_Order)
	begin
		--update price 
		update Card_Order
		set Total_Sum = Total_Sum / i.Discount
		from Card_Order_Discount i
		where Card_Order.ID_Order = i.ID_Order and i.ID_Order = @ID_Order
		--delete Card_Order_Discount
		delete from Card_Order_Discount
		where ID_Order = @ID_Order
		print N'success'
	end
end
go
alter function fn_selectOrderAddrss
(@ID_Order char(5))
returns table
as
return
(	
	select ID_Order, co.ID_Account, Total_Quantity,
			Total_Sum,format(co.Date,'yyyy-MM-dd HH:mm tt') as Date,
			CONCAT_WS(', ',CONCAT_WS(' ',aa.Number,aa.Street),aa.District,aa.City) as 'Address',co.Rank
	from dbo.Card_Order co
	join dbo.Account_Address aa on co.ID_Account=aa.ID_Account
	where ID_Order = @ID_Order and aa.Choose = 1
)
go
declare @uu char(5)='1234&'
select LEFT(@uu,LEN(@uu)-1)