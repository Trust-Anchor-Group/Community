AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

({
	"link":Required(Str(PLink)),
	"message":Required(Str(PMessage))
}:=Posted) ??? BadRequest("Invalid request.");

BareJid:=QuickLoginUser.Properties.JID;
if empty(BareJid) then BadRequest("User lacks a proper JID in the identity.");
if empty(QuickLoginUser.UserName) then BadRequest("User lacks a proper name in the identity.");
if empty(QuickLoginUser.AvatarUrl) then BadRequest("User lacks a proper photo in the identity.");

Post:=select top 1 * from Community_Posts where Host=Request.Host and Link=PLink;
if !exists(Post) then NotFound("Post not found.");

PMessage:=CommunityPrepareText(PMessage,50000);

TP:=NowUtc;
Reply:=insert into Community_Replies object
{
	Created:TP,
	Updated:TP,
	Host:Post.Host,
	Link:PLink,
	Reply:"",
	BareJid:BareJid,
	UserId:Base64UrlEncode(Sha3_256(Utf8Encode(BareJid))),
	UserName:QuickLoginUser.UserName,
	AvatarUrl:QuickLoginUser.AvatarUrl,
	Markdown:PMessage,
	NrUp:0,
	NrDown:0,
	Up:{},
	Down:{}
};

IncCounter("Community.Posts.Replies."+PLink);

GW:=Waher.IoTGateway.Gateway;
ReplyFileName:=null;
if GW.HttpServer.TryGetFileName("/Community/ReplyInline.md",ReplyFileName) then
(
	Event:=
	{
		"ParentId":Post.ObjectId,
		"ObjectId":Reply.ObjectId,
		"PostId":Post.ObjectId,
		"ParentChain":[],
		"Html":CommunityDocument(ReplyFileName).GenerateHTML()
	};

	PushEvent("/Community/Index.md","ReplyCreated",Event);
	PushEvent("/Community/Author/"+Post.UserId,"ReplyCreated",Event);
	PushEvent("/Community/Post/"+Post.Link,"ReplyCreated",Event);

	foreach Tag in Post.Tags do
		PushEvent("/Community/Tag/"+Tag,"ReplyCreated",Event);
);

{
	"objectId":Reply.ObjectId
}
