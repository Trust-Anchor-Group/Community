AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

({
	"link":Optional(Str(PLink)),
	"replyId":Optional(Str(PReplyId)),
	"message":Required(Str(PMessage))
}:=Posted) ??? BadRequest("Invalid request.");

BareJid:=QuickLoginUser.Properties.JID;
if empty(BareJid) then BadRequest("User lacks a proper JID in the identity.");
if empty(QuickLoginUser.UserName) then BadRequest("User lacks a proper name in the identity.");
if empty(QuickLoginUser.AvatarUrl) then BadRequest("User lacks a proper photo in the identity.");

if !empty(PLink) then
(
	Post:=select top 1 * from Community_Posts where Link=PLink;
	if !exists(Post) then NotFound("Post not found.");

	Recipient:=Post.BareJid;
)
else if !empty(PReplyId) then
(
	Reply:=select top 1 * from Community_Replies where ObjectId=PReplyId;
	if !exists(Reply) then NotFound("Reply not found.");

	Recipient:=Reply.BareJid;
)
else
	BadRequest("Post Link or Reply not specified.");

PMessage:=CommunityPrepareText(PMessage,50000);
PMessage:=Replace(PMessage,"(?![` \\t])(?<=```[` \\t]*)[^\\r\\n:]{0,12}?(async|layout|[^\\t -~\\r\\n])[^\\r\\n:]*","text","i");

SendFormattedMessage(Recipient,PMessage);
