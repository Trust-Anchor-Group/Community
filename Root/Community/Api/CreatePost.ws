AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

({
	"title":Required(Str(PTitle)),
	"text":Required(Str(PText)),
	"link":Required(Str(PLink)),
	"tags":Required(Str(PTags)[])
}:=Posted) ??? BadRequest("Invalid request.");

PTitle:=CommunityPrepareTitle(PTitle);
PTags:=CommunityPrepareTags(PTags);
if empty(PLink) then BadRequest("Empty link not permitted.");
if PLink.Length>300 then BadRequest("The link is too long. It can have at most 300 characters.");
if !(PLink like "[\\w\\-]+") then BadRequest("Link can only contain letters, digits, hyphens and underscores.");

BareJid:=QuickLoginUser.Properties.JID;
if empty(BareJid) then BadRequest("User lacks a proper JID in the identity.");
if empty(QuickLoginUser.UserName) then BadRequest("User lacks a proper name in the identity.");
if empty(QuickLoginUser.AvatarUrl) then BadRequest("User lacks a proper photo in the identity.");
if ((select count(*) from Community_Posts where Link=PLink)??0)>0 then BadRequest("Link already taken.");

PText:=CommunityPrepareText(PText,250000);
Result:=CommunityPreparePost(PTitle,PText,PTags);

TP:=NowUtc;
UserId:=Base64UrlEncode(Sha3_256(Utf8Encode(BareJid)));
Post:=insert into Community_Posts object
{
	Created:TP,
	Updated:TP,
	Host:Request.Host,
	Link:PLink,
	BareJid:BareJid,
	UserId:UserId,
	UserName:QuickLoginUser.UserName,
	AvatarUrl:QuickLoginUser.AvatarUrl,
	Title:PTitle,
	Text:PText,
	Tags:PTags,
	Markdown:Result,
	NrUp:0,
	NrDown:0,
	Up:{},
	Down:{}
};

IncCounter("Community.Posts.Created.Total");

foreach Tag in PTags do
(
	insert into Community_PostRef object
	{
		Host:Post.Host,
		Tag:Tag,
		Created:TP,
		Link:PLink
	};

	IncCounter("Community.Posts.Created.Tag."+Tag);
);

GW:=Waher.IoTGateway.Gateway;
FullLink:=GW.GetUrl("/Community/Post/"+PLink);
GW.SendNotification("Community post added ["+MarkdownEncode(PTitle)+"]("+FullLink+")");
LogNotice("Community post added.\r\n\r\n"+Result,
{
	"Object":PLink,
	"Actor":BareJid,
	"UserName":QuickLoginUser.UserName,
	"AvatarUrl":QuickLoginUser.AvatarUrl,
	"Title":PTitle,
	"URL":FullLink
});

PostFileName:=null;
if GW.HttpServer.TryGetFileName("/Community/PostInline.md",PostFileName) then
(
	Event:=
	{
		Host:Post.Host,
		ObjectId:Post.ObjectId,
		Html:CommunityDocument(PostFileName).GenerateHTML()
	};

	PushEvent("/Community/Index.md","PostCreated",Event);
	PushEvent("/Community/Author/"+UserId,"PostCreated",Event);

	foreach Tag in PTags do
		PushEvent("/Community/Tag/"+Tag,"PostCreated",Event);
);

{
	"valid": true,
	"link": "/Community/Post/"+PLink
}

