({
	"offset":Required(Int(POffset)>=0),
	"maxCount":Required(Int(PMaxCount)>0),
	"link":Required(Str(PLink)),
	"reply":Required(Str(PReply))
}:=Posted) ??? BadRequest("Invalid request.");

if PMaxCount>50 then BadRequest("At most 50 replies can be returned at a time.");

Post:=select top 1 * from Community_Posts where Host=Request.Host and Link=PLink;
if !exists(Post) then NotFound("Post not found.");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));

ReplyFileName:=null;
GW:=Waher.IoTGateway.Gateway;
if !GW.HttpServer.TryGetFileName("/Community/ReplyInline.md",ReplyFileName) then ServiceUnavailable("Community Service not available.");

Replies:=
	select top PMaxCount 
		* 
	from 
		Community_Replies
	where
		Link=PLink and
		Reply=PReply
	order by 
		Created desc 
	offset 
		POffset;

LoadMore:=count(Replies)=PMaxCount;

{
	"replies":[foreach Reply in Replies do
		(
			{
				"html":(CommunityDocument(ReplyFileName).GenerateHTML() ??? "Unable to show this reply."),
				"userName":Reply.UserName,
				"created":Str(Reply.Created),
				"updated":Str(Reply.Updated),
				"link":Reply.Link,
				"id":Reply.ObjectId
			}
		)],
	"more":LoadMore
}