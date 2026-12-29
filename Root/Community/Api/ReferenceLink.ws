AuthenticateSession(Request,"QuickLoginUser");

({
	"title":Required(Str(PTitle))
}:=Posted) ??? BadRequest("Invalid request.");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));

{
	"link": CommunityCreateLink(PTitle)
}
