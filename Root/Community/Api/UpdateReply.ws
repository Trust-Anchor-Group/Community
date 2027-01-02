AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

({
	"objectId":Required(Str(PObjectId)),
	"text":Required(Str(PText))
}:=Posted) ??? BadRequest("Invalid request.");

Reply:=select top 1 * from Community_Replies where ObjectId=PObjectId;
if !exists(Reply) then NotFound("Reply not found.");

Post:=select top 1 * from Community_Posts where Link=Reply.Link;
if !exists(Post) then NotFound("Post not found.");

Html:=CommunityUpdateReply(QuickLoginUser,Reply,Post,PText,false);

{
	"valid": true,
	"html": Html
}
