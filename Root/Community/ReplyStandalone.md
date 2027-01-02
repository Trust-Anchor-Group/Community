Title: Reply to {{Post.Title.Replace("\r"," ").Replace("\n"," ")}}
Description: Contains contents of a community reply, and of the post it belongs to.
Date: {{Reply.Updated}}
Author: {{Reply.UserName.Replace("\r"," ").Replace("\n"," ")}}
Master: /Community/Master.md
JavaScript: /Community/ReplyStandalone.js
Script: Community.script

===========

{{
if exists(Request) and UrlDecode(Request.Header.Resource) like "(?i).*(Post|Reply)[^/]*e\\.md.*" then NotFound("Page not found.");

PostFileName:=null;
ReplyFileName:=null;
GW:=Waher.IoTGateway.Gateway;
if !GW.HttpServer.TryGetFileName("/Community/PostInline.md",PostFileName) then ServiceUnavailable("Community Service not available.");
if !GW.HttpServer.TryGetFileName("/Community/ReplyInline.md",ReplyFileName) then ServiceUnavailable("Community Service not available.");

/* The newest replies to the reply are shown below it. */

LinkedReply:=Reply;
LinkedReplyId:=Reply.ObjectId;
PLink:=Reply.Link;
N:=5;
Replies:=
	select top N 
		* 
	from 
		Community_Replies
	where
		Link=PLink and
		Reply=LinkedReplyId
	order by 
		Created desc;

Sections:="";
foreach Reply in Replies do
	Sections+=CommunitySection("",CommunityMarkdown(ReplyFileName,""));

if count(Replies)=N then
	Sections+="<button id=\"LoadMoreButton\" class=\"posButton\" type=\"button\" onclick=\"LoadMoreReplies(this,"+N+","+N+","+
		HtmlAttributeEncode(JsonEncode(PLink))+",'"+LinkedReplyId+"')\">Load More</button>\r\n\r\n";

Reply:=LinkedReply;
Section:=CommunitySection("linkedReply",CommunityMarkdown(ReplyFileName,Sections));

/* The reply is placed in the reply it answers, which is placed in the one that reply answers, and so on. The first one is placed in the post.
   In long discussions, a link leads to the earlier replies. */

ParentId:=LinkedReply.Reply;
NrParents:=0;
while !empty(ParentId) and NrParents<10 do
(
	Reply:=select top 1 * from Community_Replies where ObjectId=ParentId;

	if exists(Reply) then
	(
		Section:=CommunitySection("",CommunityMarkdown(ReplyFileName,Section));
		ParentId:=Reply.Reply;
		NrParents++
	)
	else
		ParentId:=null
);

if !empty(ParentId) then
	Section:="<p><a href=\"/Community/Reply/"+ParentId+"\">Earlier replies</a></p>\r\n\r\n"+Section;

]]((CommunityMarkdown(PostFileName,Section) ))[[
}}
