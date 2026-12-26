({
	"link":Required(Str(PLink))
}:=Posted) ??? BadRequest("Invalid request.");

Post:=select top 1 * from Community_Posts where Host=Request.Host and Link=PLink;
if !exists(Post) then NotFound("Post not found.");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));

Result:="";
First:=true;
foreach Row in CommunitySafeText(Post.Markdown).Replace("\r\n","\n").Replace("\r","\n").Split("\n",System.StringSplitOptions.None) do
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
