AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

({
	"link":Required(Str(PLink)),
	"message":Required(Str(PMessage))
}:=Posted) ??? BadRequest("Invalid request.");

Post:=select top 1 * from Community_Posts where Host=Request.Host and Link=PLink;
if !exists(Post) then NotFound("Post not found.");

Reply:=CommunityCreateReply(QuickLoginUser,Post,null,PMessage,false);

{
	"objectId":Reply.ObjectId
}
