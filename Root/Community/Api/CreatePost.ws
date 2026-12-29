AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

({
	"title":Required(Str(PTitle)),
	"text":Required(Str(PText)),
	"link":Required(Str(PLink)),
	"tags":Required(Str(PTags)[])
}:=Posted) ??? BadRequest("Invalid request.");

Post:=CommunityCreatePost(QuickLoginUser,Request.Host,PLink,PTitle,PText,PTags,false);

{
	"valid": true,
	"link": "/Community/Post/"+Post.Link
}
