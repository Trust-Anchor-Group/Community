AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

({
	"objectId":Required(Str(ReplyId))
}:=Posted) ??? BadRequest("Invalid request.");

BareJid:=QuickLoginUser.Properties.JID;
if empty(BareJid) then BadRequest("User lacks a proper JID in the identity.");

Reply:=select top 1 * from Community_Replies where ObjectId=ReplyId;
if !exists(Reply) then NotFound("Reply not found.");
if Reply.BareJid!=BareJid then Forbidden("You can only delete your own replies.");

ReplyPages:=CommunityReplyPages(Reply.Link);
DeleteObject(Reply);

DecCounter("Community.Reply.Views."+ReplyId,GetCounter("Community.Reply.Views."+ReplyId));
DecCounter("Community.Reply.Replies."+ReplyId,NrReplies:=GetCounter("Community.Reply.Replies."+ReplyId));
DecCounter("Community.Posts.Replies."+Reply.Link,NrReplies+1);

Post:=select top 1 * from Community_Posts where Host=Request.Host and Link=Reply.Link;

ParentChain:=[];

ParentId:=Reply.Reply;
while !empty(ParentId) do
(
	Parent:=select top 1 * from Community_Replies where ObjectId=ParentId;
	if exists(Parent) then
	(
		ParentChain:=join(ParentChain,Parent.ObjectId);
		ParentId:=Parent.Reply;
	)
	else
		ParentId:=null;
);

Event:=
{
	ObjectId:ReplyId,
	ParentChain:ParentChain,
	PostId:Post?.ObjectId
};

if exists(Post) then
	CommunityPushEvent("ReplyDeleted",Event,Post,ReplyPages);

Background(
(
	Branch:={};

	GetBranch(ObjectId,FirstLevel):=
	(
		foreach Reply in select * from Community_Replies where Link=Reply.Link and Reply=Reply.ObjectId do
		(
			Branch[Reply.ObjectId]:=Reply;
			GetBranch(Reply.ObjectId,false);
		)
	);

	GetBranch(Reply.ObjectId,true);

	foreach ParentId in ParentChain do
		DecCounter("Community.Reply.Replies."+ParentId,NrReplies+1);

	foreach Reply in Branch.Values do
	(
		ReplyId:=Reply.ObjectId;

		DecCounter("Community.Reply.Views."+ReplyId,GetCounter("Community.Reply.Views."+ReplyId));
		DecCounter("Community.Reply.Replies."+ReplyId,GetCounter("Community.Reply.Replies."+ReplyId));

		DeleteObject(Reply);

		Event:=
		{
			ObjectId:ReplyId,
			ParentChain:ParentChain,
			PostId:Post?.ObjectId
		};

		if exists(Post) then
			CommunityPushEvent("ReplyDeleted",Event,Post,ReplyPages);
	)
));

Event
