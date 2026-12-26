Title: Private Message
Description: This page allows you to send a private message to the author of a post or a reply.
Date: 2022-12-22
Author: Peter Waher
Master: Master.md
UserVariable: QuickLoginUser
Login: Login.md
Parameter: PLink
Parameter: Reply

================================================================

Send Private Message
======================

To send a private message to **{{
if !empty(PLink) then
(
	Post:=select top 1 * from Community_Posts where Link=PLink;
	if !exists(Post) or Contains(Post.Link,"{") then NotFound("Post not found.");

	ReplyId:="";
	MarkdownEncode(Post.UserName)
)
else if !empty(Reply) then
(
	ReplyId:=Reply;
	Reply:=select top 1 * from Community_Replies where ObjectId=ReplyId;
	if !exists(Reply) then NotFound("Reply not found.");

	ReplyId:=Reply.ObjectId;
	MarkdownEncode(Reply.UserName)
)
else
	BadRequest("Post Link or Reply not specified.")
}}**, type the message below, and press *Send*. You can format the message using 
[Markdown](/Markdown.md). You can see a preview of your message at the bottom of the page.

**Note**: The recipient of messages sent using this form, will also receive information about your identity. Anonymous
messaging cannot be performed using this service.

<form>

<input type="hidden" name="Type" id="Type" value="Message"/>
<input type="hidden" name="Title" id="Title" value=""/>
<input type="hidden" name="ReferenceLink" id="ReferenceLink" value="{{PLink}}"/>
<input type="hidden" name="ReplyId" id="ReplyId" value="{{ReplyId}}"/>
<input type="hidden" name="Tag" id="Tag"/>

<p>
<label for="Text">Text of message:</label>  
![](/MarkdownEditor.md?Scale=true)
<textarea name="Text" id="Text" onkeydown="TrapTab(this,DefaultProperties(),event)" onpaste="PasteContent(this,DefaultProperties(),event)" autofocus required>
</textarea>
</p>

<p>
<ul id="Tags" class="Tags noTags">
<li id="EndOfTags" class="EndOfTags"/>
</ul>
</p>

<button id="CreateButton" type="button" class="posButton" onclick="SendMessage()">Send</button>
<button type="button" class="negButton" onclick="ClearPost()">Clear</button>
{{if !empty(PLink) then ]]<button type="button" onclick="QuotePost('((PLink))',DefaultProperties())">Quote Post</button>
[[ else ]]<button type="button" onclick="QuoteReply('((ReplyId))',DefaultProperties())">Quote Reply</button>
[[}}

</form>
<fieldset>
<legend>{{empty(PLink) ? "Reply" : "Post"}}</legend>

{{
InlineFileName:=null;
GW:=Waher.IoTGateway.Gateway;
if !GW.HttpServer.TryGetFileName(empty(PLink) ? "/Community/ReplyInline.md" : "/Community/PostInline.md",InlineFileName) then ServiceUnavailable("Community Service not available.");

PageSettings:=Variables[" MarkdownSettings "];
InlineSettings:=Create(Waher.Content.Markdown.MarkdownSettings,PageSettings.EmojiSource,false,Variables);
InlineSettings.AllowInlineScript:=false;
InlineSettings.AllowScriptTag:=false;
InlineSettings.HttpxProxy:=PageSettings.HttpxProxy;
InlineSettings.LocalHttpxResourcePath:=PageSettings.LocalHttpxResourcePath;
InlineDoc:=Waher.Content.Markdown.MarkdownDocument.CreateAsync(System.IO.File.ReadAllText(InlineFileName),InlineSettings,[]);
Variables[" MarkdownSettings "]:=PageSettings;
]]{InlineDoc}[[
}}

</fieldset>