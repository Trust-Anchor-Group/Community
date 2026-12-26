AuthenticateSession(Request,"QuickLoginUser");

ScriptFileName:=null;
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName("/Community/Community.script",true,ScriptFileName) then ServiceUnavailable("Community Service not available.");
eval(LoadFile(ScriptFileName,"text/plain"));
CommunityCheckRequest(Request);

BareJid:=QuickLoginUser.Properties.JID;
if empty(BareJid) then BadRequest("User lacks a proper JID in the identity.");

Author:=QuickLoginUser.UserName;
if empty(Author) then BadRequest("User lacks a proper name in the identity.");

({
	"Image":Required(Image),
	"Image_Binary":Required(ImageBinary),
	"Image_ContentType":Required(Str(ImageContentType)),
	"Image_FileName":Required(Str(ImageFileName))
}:=Posted) ??? BadRequest("Invalid request.");

/* Other image formats, such as SVG, can contain script. */

Extension:=
	{
		"image/png":"png",
		"image/jpeg":"jpg",
		"image/jpg":"jpg",
		"image/gif":"gif",
		"image/webp":"webp",
		"image/bmp":"bmp"
	}[LowerCase(Trim(ImageContentType))] ??? null;

if empty(Extension) then BadRequest("Only PNG, JPEG, GIF, WEBP and BMP images can be uploaded.");
if ImageBinary.Length>20971520 then BadRequest("The image is too large. It can have at most 20 MB.");
if ((Image.Width*Image.Height) ??? 0)<=0 then BadRequest("The image cannot be read.");

/* The file name becomes part of a web address, and of the text. Only simple characters are used. */

i:=ImageFileName.LastIndexOf(".");
if i>=0 then ImageFileName:=ImageFileName.Substring(0,i);

ImageFileName:=Trim(Left(System.Text.RegularExpressions.Regex.Replace(Left(ImageFileName,250),"[^\\w ()\\-]","_"),100));
if empty(ImageFileName) then ImageFileName:="Image";
if ImageFileName like "(?i)(?:con|prn|aux|nul|(?:com|lpt)[\\d\\u00b9\\u00b2\\u00b3])" then ImageFileName:="_"+ImageFileName;	/* Names of devices */

ImageFileName0:=ImageFileName;

TP:=NowUtc;
ImageFileName:="/Community/Images/"+Str(TP.Year)+"/"+(TP.Month<10?"0":"")+Str(TP.Month)+"/"+(TP.Day<10?"0":"")+Str(TP.Day)+"/"+ImageFileName;

FileName:="";
if !Waher.IoTGateway.Gateway.HttpServer.TryGetFileName(ImageFileName,false,FileName) then BadRequest("Unable to save file.");

Directory:=System.IO.Path.GetDirectoryName(FileName);
if !System.IO.Directory.Exists(Directory) then System.IO.Directory.CreateDirectory(Directory);

Suffix:="";
i:=1;
while (System.IO.File.Exists(FileName+Suffix+"."+Extension)) do
	Suffix:=" ("+Str(++i)+")";

FileName+=Suffix+"."+Extension;
ImageFileName+=Suffix+"."+Extension;

SaveFile(ImageBinary, FileName);

Url:=Waher.IoTGateway.Gateway.GetUrl(ImageFileName);
Report:="Image saved (by `"+Author+"`):\r\n\r\n![`"+MarkdownEncode(ImageFileName)+"`]("+Url+" "+Image.Width+" "+Image.Height+")";

LogInformation("Image saved.",
{
	"Object":ImageFileName,
	"Actor":BareJid,
	"URL":Url,
	"FileName":FileName,
	"Author":Author
});

"!["+MarkdownEncode(ImageFileName0)+"]("+ImageFileName.Replace(" ","%20").Replace("(","%28").Replace(")","%29")+" "+Image.Width+" "+Image.Height+")";
