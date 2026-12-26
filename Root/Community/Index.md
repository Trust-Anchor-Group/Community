Title: Community
Description: Main page for the Community service.
Date: 2022-12-16
Author: Peter Waher
Master: Master.md

{{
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
		Host=RequestHost
	order by 
		Created desc;

LoadMore:=count(Posts)=N;

PageSettings:=Variables[" MarkdownSettings "];
PostSettings:=Create(Waher.Content.Markdown.MarkdownSettings,PageSettings.EmojiSource,false,Variables);
PostSettings.AllowInlineScript:=false;
PostSettings.AllowScriptTag:=false;
PostSettings.HttpxProxy:=PageSettings.HttpxProxy;
PostSettings.LocalHttpxResourcePath:=PageSettings.LocalHttpxResourcePath;
PostDocs:=[foreach Post in Posts do (Waher.Content.Markdown.MarkdownDocument.CreateAsync(System.IO.File.ReadAllText(PostFileName),PostSettings,[]) ??? "Unable to show this post.")];
Variables[" MarkdownSettings "]:=PageSettings;

PostNr:=0;
foreach Post in Posts do
(
	]]

====================

{PostDocs[PostNr++]}

[[;
);
}}

==================

Community
==================

Welcome to Community. You can add posts by going to the *Actions* menu above, and selecting *Create New Post*.

**Note** that posts you add, will be made public in your name. You will however, be able to edit and delete your posts,
if you choose to.

{{if LoadMore then ]]
<button id="LoadMoreButton" class='posButton' type="button" onclick='LoadMore(this,((N)),((N)),"","")'>Load More</button>
[[}}

