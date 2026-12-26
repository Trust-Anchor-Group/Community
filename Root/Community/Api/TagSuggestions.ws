AuthenticateSession(Request,"QuickLoginUser");

({
	"tagEdit":Optional(Str(PTagEdit))
}:=Posted) ??? BadRequest("Invalid request.");

if empty(PTagEdit) or PTagEdit.Length>100 then
	Suggestions:=null
else
(
	Suggestions:=select top 50 
		Key.Substring(28)
	from 
		RuntimeCounter 
	where 
		Key like ("Community.Posts.Created.Tag.%"+PTagEdit.Replace("%","")+"%") and
		Counter>0
	order by 
		Key
);

{
	"suggestions": Suggestions
}

