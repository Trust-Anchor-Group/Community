AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

({
	"objectId":Required(Str(PObjectId)),
	"title":Required(Str(PTitle)),
	"text":Required(Str(PText)),
	"tags":Required(Str(PTags)[])
}:=Posted) ??? BadRequest("Invalid request.");

PTitle:=CommunityPrepareTitle(PTitle);
PTags:=CommunityPrepareTags(PTags);

BareJid:=QuickLoginUser.Properties.JID;
if empty(BareJid) then BadRequest("User lacks a proper JID in the identity.");
if empty(QuickLoginUser.UserName) then BadRequest("User lacks a proper name in the identity.");
if empty(QuickLoginUser.AvatarUrl) then BadRequest("User lacks a proper photo in the identity.");

Post:=select top 1 * from Community_Posts where ObjectId=PObjectId;
if !exists(Post) then NotFound("Post not found.");
if Post.BareJid!=BareJid then Forbidden("You can only update your own posts.");

PText:=CommunityPrepareText(PText,250000);
Result:=CommunityPreparePost(PTitle,PText,PTags);

PrevTags:={};
AllTags:={};
foreach Tag in Post.Tags do 
(
	PrevTags[Tag]:=true;
	AllTags[Tag]:=true;
);

OldTitle:=Post.Title;

TP:=NowUtc;
Post.Updated:=TP;
Post.UserName:=QuickLoginUser.UserName;
Post.AvatarUrl:=QuickLoginUser.AvatarUrl;
Post.Title:=PTitle;
Post.Text:=PText;
Post.Tags:=PTags;
Post.Markdown:=Result;
UpdateObject(Post);

CurrentTags:={};
foreach Tag in PTags do 
(
	CurrentTags[Tag]:=true;
	AllTags[Tag]:=true;
);

foreach Tag in CurrentTags.Keys do
(
	if !PrevTags.Remove(Tag) then
	(
		insert into Community_PostRef object
		{
			Host:Post.Host,
			Tag:Tag,
			Created:Post.Created,
			Link:Post.Link
		};

		IncCounter("Community.Posts.Created.Tag."+Tag);
	)
);

foreach Tag in PrevTags.Keys do
(
	delete from Community_PostRef where Tag=Tag and Link=Post.Link;
	DecCounter("Community.Posts.Created.Tag."+Tag);
);

GW:=Waher.IoTGateway.Gateway;
FullLink:=GW.GetUrl("/Community/Post/"+Post.Link);
GW.SendNotification("Community post updated ["+MarkdownEncode(PTitle)+"]("+FullLink+")");
LogNotice("Community post updated.\r\n\r\n"+Result,
{
	"Object":Post.Link,
	"Actor":BareJid,
	"UserName":QuickLoginUser.UserName,
	"AvatarUrl":QuickLoginUser.AvatarUrl,
	"Title":PTitle,
	"URL":FullLink
});

Html:=CommunityHtml(Result);

Event:=
{
	ObjectId:Post.ObjectId,
	Updated:TP.ToLocalTime().ToString(),
	Html:Html
};

PushEvent("/Community/Index.md","PostUpdated",Event);
PushEvent("/Community/Author/"+Post.UserId,"PostUpdated",Event);
PushEvent("/Community/Post/"+Post.Link,"PostUpdated",Event);

foreach Tag in PTags do
	PushEvent("/Community/Tag/"+Tag,"PostUpdated",Event);

if OldTitle!=PTitle then
	PushEvent("/Community/Post/"+Post.Link,"TitleUpdated",PTitle);

{
	"valid": true,
	"link": "/Community/Post/"+Post.Link,
	"html": Html
}

