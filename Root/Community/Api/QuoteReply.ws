({
	"objectId":Required(Str(PObjectId))
}:=Posted) ??? BadRequest("Invalid request.");

Reply:=select top 1 * from Community_Replies where ObjectId=PObjectId;
if !exists(Reply) then NotFound("Reply not found.");

Post:=select top 1 * from Community_Posts where Host=Request.Host and Link=Reply.Link;
if !exists(Post) then NotFound("Reply not found.");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));

Result:="";
First:=true;
foreach Row in CommunitySafeText(Reply.Markdown).Replace("\r\n","\n").Replace("\r","\n").Split("\n",System.StringSplitOptions.None) do
(
	if First then
		First:=false
	else
		Result+="\r\n";

	Result+=">\t"+Row;
);

{
	"quote": Result
}
