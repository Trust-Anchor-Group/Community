AuthenticateSession(Request,"QuickLoginUser");

({
	"objectId":Required(Str(PObjectId))
}:=Posted) ??? BadRequest("Invalid request.");

Reply:=select top 1 * from Community_Replies where ObjectId=PObjectId;
if !exists(Reply) then NotFound("Reply not found.");
if Reply.BareJid!=QuickLoginUser.Properties.JID then Forbidden("Reply is not yours.");

TextSettings:=Create(Waher.Content.Markdown.MarkdownSettings);
TextSettings.AllowHtml:=false;
TextSettings.AllowInlineScript:=false;
CleanText:=Waher.Content.Markdown.MarkdownDocument.CreateAsync("BodyOnly: 1\r\nAllowScriptTag: false\r\n\r\n"+Reply.Markdown,TextSettings,[]).GenerateMarkdown(true);
Html:=MarkdownToHtml("{{Variables[' MarkdownSettings '].AllowInlineScript:=false;Variables[' MarkdownSettings '].AllowScriptTag:=false;CleanText}}");
Variables[" MarkdownSettings "].AllowInlineScript:=true;
Variables[" MarkdownSettings "].AllowScriptTag:=true;

{
	"Text":Reply.Markdown,
	"Html":Html
}
