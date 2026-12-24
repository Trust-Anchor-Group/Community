AuthenticateSession(Request,"QuickLoginUser");

({
	"objectId":Required(Str(PObjectId))
}:=Posted) ??? BadRequest("Invalid request.");

Reply:=select top 1 * from Community_Replies where ObjectId=PObjectId;
if !exists(Reply) then NotFound("Reply not found.");
if Reply.BareJid!=QuickLoginUser.Properties.JID then Forbidden("Reply is not yours.");

Html:=MarkdownToHtml("{{Variables[' MarkdownSettings '].AllowInlineScript:=false;Reply.Markdown}}");
Variables[" MarkdownSettings "].AllowInlineScript:=true;

{
	"Text":Reply.Markdown,
	"Html":Html
}
