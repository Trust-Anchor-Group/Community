AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

({
	"objectId":Required(Str(PObjectId)),
	"up":Required(Boolean(PUp))
}:=Posted) ??? BadRequest("Invalid request.");

Country:=QuickLoginUser.Properties.COUNTRY ??? null;
if empty(Country) then BadRequest("User identity lacks country information.");

PNr:=QuickLoginUser.Properties.PNR ??? null;
if empty(PNr) then BadRequest("User identity lacks personal number information.");

Reply:=select top 1 * from Community_Replies where ObjectId=PObjectId;
if !exists(Reply) then NotFound("Reply not found.");

VoteKey:=Base64Encode(Sha2_256(Utf8Encode(Country+":"+PNr+":"+Reply.ObjectId)));

Post:=select top 1 * from Community_Posts where Link=Reply.Link;
if !exists(Post) then NotFound("Post not found.");

if PUp then
(
	Reply.Up[VoteKey]:=true;
	Reply.Down.Remove(VoteKey);
)
else
(
	Reply.Down[VoteKey]:=true;
	Reply.Up.Remove(VoteKey);
);

Reply.NrUp:=Reply.Up.Count;
Reply.NrDown:=Reply.Down.Count;
UpdateObject(Reply);


Event:=
{
	ObjectId:Reply.ObjectId,
	NrUp:Reply.NrUp,
	NrDown:Reply.NrDown
};

CommunityPushEvent("VotesUpdated",Event,Post,CommunityReplyPages(Post.Link));

{
	"nrUp": Reply.NrUp,
	"nrDown": Reply.NrDown
}

