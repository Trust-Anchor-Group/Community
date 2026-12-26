({
	"query":Required(Str(PQuery)),
	"source":Required(Str(PSource)),
	"order":Required(Str(POrder)),
	"strict":Required(Boolean(PStrict)),
	"offset":Required(Int(POffset)>=0),
	"maxCount":Required(Int(PMaxCount)>0)
}:=Posted) ??? BadRequest("Invalid request.");

if empty(Trim(PQuery)) then BadRequest("Empty query not permitted.");
if PQuery.Length>1000 then BadRequest("The query is too long. It can have at most 1000 characters.");
if PMaxCount>50 then BadRequest("At most 50 items can be returned at a time.");
if !(POrder in ["Relevance","Occurrences","Newest","Oldest"]) then BadRequest("Invalid order");

if PSource="Posts" then
(
	Index:="FTS_Community_Posts";
	ItemResource:="/Community/PostInline.md";
)
else if PSource="Replies" then
(
	Index:="FTS_Community_Replies";
	ItemResource:="/Community/ReplyInline.md";
)
else
	BadRequest("Invalid source");

try
	Result:=Search(Index,PQuery,PStrict,POffset,PMaxCount,POrder)
catch
	BadRequest("Unable to perform search. Check the query.");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));

ItemFileName:=null;
GW:=Waher.IoTGateway.Gateway;
if !GW.HttpServer.TryGetFileName(ItemResource,ItemFileName) then ServiceUnavailable("Resource for display items not found.");

[foreach Item in Result do
(
	if !exists(Item) then
		Post:=null
	else if PSource="Posts" then
		Post:=Item
	else
	(
		Reply:=Item;
		Post:=select top 1 * from Community_Posts where Host=Request.Host and Link=Reply.Link;
	);

	/* The search index contains the posts and replies of all domains. */

	if exists(Post) and Post.Host=Request.Host then
	{
		"objectId":Item.ObjectId,
		"html":(CommunityDocument(ItemFileName).GenerateHTML() ??? "Unable to show this item.")
	}
	else
		null;
)];
