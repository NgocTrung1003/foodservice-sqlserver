use FoodService
go
--insert, update, delete video-------------------------------------------------------------------------------------------------
alter proc sp_Video_insert
@Link_video varchar(300), @Picture varchar(300) null
as
begin
	set nocount on
	if(@Link_video is not null)
	begin
		declare @count_temp smallint = (select count(*) from dbo.Video)
		declare @count_temp2 smallint = @count_temp
		while @count_temp < @count_temp2 + 1
		begin
			set @count_temp += 1
			if(@count_temp <= 9)
			begin
				insert into Video(ID_Video,Link_video,Picture)
				values(concat_ws('','VD00',@count_temp),@Link_video,isnull(@Picture,'#data'))
				set @count_temp2 -= 1;
				select * from dbo.Video where ID_Video = concat_ws('','VD00',@count_temp)
			end
			else if(@count_temp > 9 and @count_temp < 100)
			begin
				insert into Video(ID_Video,Link_video,Picture)
				values(concat_ws('','VD0',@count_temp),@Link_video,isnull(@Picture,'#data'))
				set @count_temp2 -= 1;
				select * from dbo.Video where ID_Video = concat_ws('','VD0',@count_temp)
			end
			else if(@count_temp > 99 and @count_temp < 1000)
			begin
				insert into Video(ID_Video,Link_video,Picture)
				values(concat_ws('','VD',@count_temp),@Link_video,isnull(@Picture,'#data'))
				set @count_temp2 -= 1;
				select * from dbo.Video where ID_Video = concat_ws('','VD',@count_temp)
			end
			else
			begin
				print N'Invaild!!!!'
				break;
			end
		end
	end
	else
	begin
		print N'Invaild, @Link_video not null !!!'
	end
end
go
alter proc sp_Video_update
@ID_video char(5) ,@Link_video varchar(300) null, @Picture varchar(300) null
as
begin
	set nocount on
	declare @temp_Link_video varchar(300) = 
			(select Link_video from dbo.Video where ID_Video = @ID_video)
	declare @temp_picture varchar(300) = 
			(select ISNULL(Picture,'#data') from dbo.Video where ID_Video = @ID_video)
	if exists (select * from dbo.Video where ID_Video = @ID_video)
	begin
		if(@Link_video != @temp_Link_video)
		begin
			update Video
			set Link_video = @Link_video
			where ID_Video=@ID_video
		end
		if(@Picture != @temp_picture)
		begin
			update Video
			set Picture=@Picture
			where ID_Video=@ID_video
		end
			select * from dbo.Video where ID_Video=@ID_video
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter trigger tr_Video_delete
on Video
instead of delete
as
begin
	set nocount on
	declare @temp bit = (select top 1 i.State from deleted i)
	declare @temp2 char(5) = (select top 1 ID_Video from deleted)
	if(@temp = 1)
	begin
		update Video
		set State = 0
		from deleted d
		where Video.ID_Video = d.ID_Video
		print N'OFF: video'
	end
	else if(@temp = 0)
	begin
		update Video
		set State = 1
		from deleted d
		where Video.ID_Video = d.ID_Video
		print N'ON: video'
	end
end
go
alter proc sp_video_StateOnOff
@ID_Video char(5)
as
begin
	if exists (select * from dbo.Video where ID_Video = @ID_Video)
	begin
		delete from dbo.Video
		where ID_Video = @ID_Video
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
select * from dbo.video
go
--insert, update Video_Detail------------------------------------------------------------------------------------------------------------
select * from dbo.Video_Detail
go
alter trigger tr_Video_Detail_upperLetterFirst
on Video_Detail
after insert, update
as
begin
	set nocount on
	declare @temp_topic nvarchar(50) = (select top 1 i.Topic_Name from inserted i)
	declare @temp_des nvarchar(max) = (select top 1 i.Description from inserted i)
	declare @temp_preparation nvarchar(max) = (select top 1 i.Preparation from inserted i)
	update Video_Detail
	set Topic_Name =UPPER(LEFT(@temp_topic,1)) + SUBSTRING(@temp_topic,2,LEN(@temp_topic)),
		Description = UPPER(LEFT(@temp_des,1)) + SUBSTRING(@temp_des,2,LEN(@temp_des)),
		Preparation = UPPER(LEFT(@temp_preparation,1)) + 
					  SUBSTRING(@temp_preparation,2,LEN(@temp_preparation))
	from inserted i
	where Video_Detail.ID_VideoDetail=i.ID_VideoDetail
end
go
alter trigger tr_Video_Detail_insert
on Video
after insert
as
begin
	set nocount on
	declare @temp char(5) = (select top 1 ID_Video from inserted)
	insert into Video_Detail(ID_VideoDetail,Topic_Name,Preparation,Description)
	values(@temp,'#data','#data','#data')
	print N'Trigger: Video_Detail_insert (success)'
end
go
alter proc sp_Video_Detail_update
@ID_VideoDetail char(5), @Topic_Name nvarchar(50),
@Preparation nvarchar(max) null, @Description nvarchar(max) null
as
begin
	declare @temp_Topic nvarchar(50) = 
			(select Topic_Name from dbo.Video_Detail where ID_VideoDetail = @ID_VideoDetail)
	declare @temp_preparation nvarchar(max) = 
			(select Preparation from dbo.Video_Detail where ID_VideoDetail = @ID_VideoDetail)
	declare @temp_des nvarchar(50) = 
			(select Description from dbo.Video_Detail where ID_VideoDetail = @ID_VideoDetail)
	if exists(select * from dbo.Video_Detail where ID_VideoDetail = @ID_VideoDetail)
	begin
		if(@Topic_Name != @temp_Topic)
		begin
			update Video_Detail
			set Topic_Name = @Topic_Name
			where ID_VideoDetail = @ID_VideoDetail
		end
		if(@Preparation != @temp_preparation)
		begin
			update Video_Detail
			set Preparation = @Preparation
			where ID_VideoDetail = @ID_VideoDetail
		end
		if(@Description != @temp_des)
		begin
			update Video_Detail
			set Description = @Description
			where ID_VideoDetail = @ID_VideoDetail
		end
			select * from dbo.Video_Detail where ID_VideoDetail = @ID_VideoDetail
	end
	else
	begin
		print N'Invaild, not value!!!'
	end
end
go
alter trigger tr_Video_Detail_updateState
on Video
after update
as
begin
	set nocount on
	update Video_Detail
	set State = i.State
	from inserted i
	where Video_Detail.ID_VideoDetail = i.ID_Video
	print N'Trigger: Video_Detail_updateState (success)'
end
go
--inser, update, delete Video_Comment------------------------------------------------------------------------------------------------------------
alter proc sp_Video_Comment_insert
@ID_Video char(5), @ID_Account char(5), @Comment nvarchar(max)
as
begin
	if exists (select * from dbo.Video_Comment where ID_Video = @ID_Video and ID_Account=@ID_Account)
	begin
		Print N'Invaid, existed!!!'
	end
	else
	begin
		insert into dbo.Video_Comment (ID_Video,ID_Account,Comment)
		values(@ID_Video,@ID_Account,@Comment)
		select * from dbo.Video_Comment where ID_Video = @ID_Video
	end
end
go
alter proc sp_Video_Comment_update
@ID_Video char(5), @ID_Account char(5), @Comment nvarchar(max)
as
begin
	declare @temp_Comment nvarchar(max) = 
			(select Comment from dbo.Video_Comment where ID_Account = @ID_Account and ID_Video = @ID_Video)
	if exists(select * from dbo.Video_Comment 
		where ID_Account = @ID_Account and ID_Video = @ID_Video)
	begin
		if(@temp_Comment != @Comment)
		begin
			update Video_Comment
			set Comment = @Comment
			where ID_Video = @ID_Video and ID_Account = @ID_Account
		end
			select * from dbo.Video_Comment 
					where ID_Account = @ID_Account and ID_Video = @ID_Video
	end
	else
	begin
		Print N'Invaild, not value!!!'
	end
end
go
alter proc sp_Video_Comment_delete
@ID_Video char(5), @ID_Account char(5)
as
begin
	declare @temp bit = (select top 1 State from dbo.Video_Comment where ID_Video = @ID_Video)
	if(@temp = 1)
	begin
		if exists (select * from dbo.Video_Comment 
			where ID_Video=@ID_Video and ID_Account = @ID_Account)
		begin
			delete from Video_Comment
			where ID_Account = @ID_Account and ID_Video = @ID_Video
			print N'success'
		end
		else
		begin
			print N'Invaild, not value!!!'
		end
	end
	else
	begin
		print N'Invaild, not exists!!'
	end
end
go
alter trigger tr_Video_Comment_stateComment
on Video
after update
as
begin
	set nocount on
	update Video_Comment
	set State = i.State
	from inserted i 
	where Video_Comment.ID_Video = i.ID_Video
	print N'Trigger: Video_Comment_stateComment (success)'
end
go
alter proc sp_Video_Comment_selectVideoComment
@ID_Video char(5)
as
begin
	declare @temp bit = (select top 1 State from dbo.Video_Comment where ID_Video = @ID_Video)
	if(@temp = 1)
	begin
		select * from dbo.Video_Comment where ID_Video=@ID_Video
	end
	else
	begin
		print N'Invaild, warning!!!'
	end
end
go
