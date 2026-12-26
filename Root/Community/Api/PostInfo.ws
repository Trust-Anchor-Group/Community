AuthenticateSession(Request,"QuickLoginUser");

({
	"objectId":Required(Str(PObjectId))
}:=Posted) ??? BadRequest("Invalid request.");

Post:=select top 1 * from Community_Posts where ObjectId=PObjectId;
if !exists(Post) then NotFound("Post not found.");
if Post.BareJid!=QuickLoginUser.Properties.JID then Forbidden("Post is not yours.");

TextSettings:=Create(Waher.Content.Markdown.MarkdownSettings);
TextSettings.AllowHtml:=false;
TextSettings.AllowInlineScript:=false;
CleanText:=Waher.Content.Markdown.MarkdownDocument.CreateAsync("BodyOnly: 1\r\nAllowScriptTag: false\r\n\r\n"+Post.Markdown,TextSettings,[]).GenerateMarkdown(true);
Html:=MarkdownToHtml("{{Variables[' MarkdownSettings '].AllowInlineScript:=false;Variables[' MarkdownSettings '].AllowScriptTag:=false;CleanText}}");
Variables[" MarkdownSettings "].AllowInlineScript:=true;
Variables[" MarkdownSettings "].AllowScriptTag:=true;

{
	"Title":Post.Title,
	"Text":Post.Text,
	"Html":Html,
	"Tags":Post.Tags
}
