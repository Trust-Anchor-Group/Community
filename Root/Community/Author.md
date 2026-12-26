Title: Author
Description: Page dedicated to an author.
Date: 2022-12-22
Author: Peter Waher
Master: /Community/Master.md
Script: Community.script
Parameter: Author

{{
if empty(Author) then BadRequest("Author not specified.");
if !(Request.Header.Resource like "(?i)/Community/Author/.*") then TemporaryRedirect("/Community/Author/"+UrlEncode(Str(Author)));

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
	where 
		Host=RequestHost and 
		UserId=Author 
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

Posts by user
==================

No more posts authored by the user could be found. You can go back to the main view by selecting *Home* in the menu above.

{{if LoadMore then ]]
<button id="LoadMoreButton" class='posButton' type="button" onclick="LoadMore(this,((N)),((N)),((HtmlAttributeEncode(JsonEncode(Author) ) )),'')">Load More</button>
[[}}

