AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

({
	"replyId":Required(Str(PReplyId)),
	"message":Required(Str(PMessage))
}:=Posted) ??? BadRequest("Invalid request.");

ParentReply:=select top 1 * from Community_Replies where ObjectId=PReplyId;
if !exists(ParentReply) then NotFound("Reply not found.");

Post:=select top 1 * from Community_Posts where Host=Request.Host and Link=ParentReply.Link;
if !exists(Post) then NotFound("Post not found.");

Reply:=CommunityCreateReply(QuickLoginUser,Post,ParentReply,PMessage,false);

{
	"objectId":Reply.ObjectId
}
