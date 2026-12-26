AuthenticateSession(Request,"QuickLoginUser");

({
	"objectId":Required(Str(PObjectId)),
	"title":Required(Str(PTitle)),
	"text":Required(Str(PText)),
	"tags":Required(Str(PTags)[])
}:=Posted) ??? BadRequest("Invalid request.");

PTitle:=Trim(PTitle.Replace("\r"," ").Replace("\n"," "));
if empty(PTitle) then BadRequest("Empty title not permitted.");
if empty(PText) then BadRequest("Empty text not permitted.");

BareJid:=QuickLoginUser.Properties.JID;
if empty(BareJid) then BadRequest("User lacks a proper JID in the identity.");
if empty(QuickLoginUser.UserName) then BadRequest("User lacks a proper name in the identity.");
if empty(QuickLoginUser.AvatarUrl) then BadRequest("User lacks a proper photo in the identity.");

Post:=select top 1 * from Community_Posts where ObjectId=PObjectId;
if !exists(Post) then NotFound("Post not found.");
if Post.BareJid!=BareJid then Forbidden("You can only update your own posts.");

Markdown:="BodyOnly: 1\r\nAllowScriptTag: false\r\n\r\n"+PText;
Settings:=Create(Waher.Content.Markdown.MarkdownSettings);
Settings.AllowHtml:=false;
Settings.AllowInlineScript:=false;
Doc:=Waher.Content.Markdown.MarkdownDocument.CreateAsync(Markdown,Settings,[]);
PText:=Doc.GenerateMarkdown(true);

Doc:=Waher.Content.Markdown.MarkdownDocument.CreateAsync("BodyOnly: 1\r\nAllowScriptTag: false\r\n\r\n# "+PTitle,Settings,[]);
Result:=Trim(Doc.GenerateMarkdown(true)) + "\r\n\r\n" + PText + "\r\n\r\n";

First:=true;
foreach Tag in PTags do
(
	if First then
		First:=false
	else
		Result+=",\r\n";

	Result+="[\\#"+MarkdownEncode(Tag)+"](/Community/Tag/"+UrlEncode(Tag)+")";
);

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

Html:=MarkdownToHtml("{{Variables[' MarkdownSettings '].AllowInlineScript:=false;Variables[' MarkdownSettings '].AllowScriptTag:=false;Result}}");
Variables[" MarkdownSettings "].AllowInlineScript:=true;
Variables[" MarkdownSettings "].AllowScriptTag:=true;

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

