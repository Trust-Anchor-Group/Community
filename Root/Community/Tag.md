Title: {{Tag2:=exists(Tag) ? Str(Tag).Replace("\r"," ").Replace("\n"," ") : "Tag"}}
Description: Page dedicated to posts tagged with #{{Tag2}}.
Date: 2022-12-22
Author: Peter Waher
Master: /Community/Master.md
Script: Community.script
Parameter: Tag

{{
if empty(Tag) then BadRequest("Tag not specified.");
if !(Request.Header.Resource like "(?i)/Community/Tag/.*") then TemporaryRedirect("/Community/Tag/"+UrlEncode(Tag2));

PostFileName:=null;
GW:=Waher.IoTGateway.Gateway;
if !GW.HttpServer.TryGetFileName("/Community/PostInline.md",PostFileName) then ServiceUnavailable("Community Service not available.");

RequestHost:=exists(Request?.Host) ? Request.Host : "";
N:=5;
Posts:=
	select top N 
		* 
	from 
		Community_Posts 
	inner join 
		Community_PostRef 
	on 
		Community_PostRef.Link=Community_Posts.Link 
	where
		Host=RequestHost and 
		Community_PostRef.Tag=Tag2
	order by 
		Created desc;

LoadMore:=count(Posts)=N;

foreach Post in Posts do
(
	]]

====================

((LoadMarkdown(PostFileName) ))

[[;
);
}}

==================

Posts tagged \#{{MarkdownEncode(Tag2)}}
=======================

No more posts with the given tag could be found. You can go back to the main view by selecting *Home* in the menu above.

{{if LoadMore then ]]
<button id="LoadMoreButton" class='posButton' type="button" onclick="LoadMore(this,((N)),((N)),'',((HtmlAttributeEncode(JsonEncode(Tag2) ) )))">Load More</button>
[[}}

