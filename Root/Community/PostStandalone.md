Title: {{Post.Title.Replace("\r"," ").Replace("\n"," ")}}
Description: Contains contents of a community post.
Date: {{Post.Updated}}
Author: {{Post.UserName.Replace("\r"," ").Replace("\n"," ")}}
Master: /Community/Master.md

===========

<div id="{{if exists(Request) and UrlDecode(Request.Header.Resource) like "(?i).*(Post|Reply)[^/]*e\\.md.*" then NotFound("Page not found.");PostId:=Str(Post.ObjectId);PostId:=Contains(PostId,":") ? Before(PostId,":") : PostId}}">
<div id="Content{{PostId}}">

{{TextSettings:=Create(Waher.Content.Markdown.MarkdownSettings);
TextSettings.AllowHtml:=false;
TextSettings.AllowInlineScript:=false;
Waher.Content.Markdown.MarkdownDocument.CreateAsync("BodyOnly: 1\r\nAllowScriptTag: false\r\n\r\n"+Post.Markdown,TextSettings,[]).GenerateMarkdown(true)}}

</div>
<hr/>
<div class='footer'>
<a href="/Community/Author/{{Post.UserId}}">
<img alt="{{HtmlAttributeEncode(Post.UserName)}}" with='64' height='64' src="{{HtmlAttributeEncode(Post.AvatarUrl)}}?Width=64&Height=64"/>
<div class='authorInfo'>
<span class='author'>{{MarkdownEncode(Post.UserName)}}</span>
<br/>
<span class='created'>{{Post.Created.ToLocalTime().ToString()}}</span>
<span class='updated' id='updated{{PostId}}' {{if Post.Updated=Post.Created then ]] style="display:none"[[}}>{{Post.Updated.ToLocalTime().ToString()}}</span>
<br/>
<span class='views'>{{IncCounter("Community.Posts.Views."+Post.Link)}}</span>
<span class='replies' id="nrReplies{{PostId}}" onclick="LoadPostReplies('{{Post.Link}}','{{PostId}}');event.preventDefault()">{{NrReplies:=GetCounter("Community.Posts.Replies."+Post.Link)}}</span>
<span class='upvotes' id="up{{PostId}}" onclick="{{exists(QuickLoginUser) ? ]]VotePost('((PostId))',true)[[ : ]]DoLogin()[[}};event.preventDefault()">{{Post.NrUp}}</span>
<span class='downvotes' id="down{{PostId}}" onclick="{{exists(QuickLoginUser) ? ]]VotePost('((PostId))',false)[[ : ]]DoLogin()[[}};event.preventDefault()">{{Post.NrDown}}</span>
</div></a>
<div class="toolbar">
<button type="button" onclick="OpenLink('/Community/Post/{{Post.Link}}')" title="Direct link to page." class="unicodeChar">🔗</button>
{{if exists(QuickLoginUser) then
(
	if QuickLoginUser.Properties.JID != Post.BareJid then ]]<button id="messageButton((PostId))" type="button" onclick="OpenLink('/Community/Message.md?PLink=((Post.Link))')" title="Send Private Message to author." class="unicodeChar">✉</button>
[[;
	]]<button id="replyButton((PostId))" type="button" onclick="ReplyToPost('((Post.Link))','((PostId))');event.preventDefault()" title="Write a public response to the post." class="unicodeChar">↩</button>
	[[;
	if QuickLoginUser.Properties.JID = Post.BareJid then ]]<button id="editButton((PostId))" type="button" onclick="EditPost('((PostId))')" title="Edit the post." class="unicodeChar">✎</button>
<button id="deleteButton((PostId))" type="button" onclick="DeletePost('((Post.Link))')" title="Delete post." class="unicodeChar negButton">🗑</button>
[[
)}}
</div>
</div>
<div id="editor{{PostId}}"></div>
<div id="reply{{PostId}}"></div>
<div id="replies{{PostId}}">

{{
ReplyFileName:=null;
GW:=Waher.IoTGateway.Gateway;
if !GW.HttpServer.TryGetFileName("/Community/ReplyInline.md",ReplyFileName) then ServiceUnavailable("Community Service not available.");

N:=5;
Replies:=
	select top N 
		* 
	from 
		Community_Replies
	where
		Link=Post.Link and
		Reply=""
	order by 
		Created desc;

LoadMore:=count(Replies)=N;
First:=true;

foreach Reply in Replies do
(
	if First then
	(
		First:=false;
		]]<fieldset class="responses"><legend>Responses</legend>[[
	);

	]]

<section>

((LoadMarkdown(ReplyFileName) ))

</section>
[[;
);

if LoadMore then ]]
<button id="LoadMoreButton" class='posButton' type="button" onclick='LoadMoreReplies(this,((N)),((N)),"((Post.Link))","")'>Load More</button>
[[;

if !First then ]]</fieldset>[[;

}}

</div>
</div>
