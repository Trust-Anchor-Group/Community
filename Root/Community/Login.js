function DisplayQuickLogin()
{
    var Div = document.getElementById("quickLoginCode");
    if (!Div)
        return;

    if (!Div.hasAttribute("data-done"))
    {
        Div.className = "QuickLogin";
        Div.setAttribute("data-done", "0");
    }
    else if (Div.getAttribute("data-done") == "1")
        return;

    var Mode = Div.getAttribute("data-mode");
    var Purpose = Div.getAttribute("data-purpose");
    var ServiceId = Div.hasAttribute("data-serviceId") ? Div.getAttribute("data-serviceId") : "";

    var xhttp = new XMLHttpRequest();
    xhttp.onreadystatechange = function ()
    {
        if (xhttp.readyState === 4)
        {
            if (xhttp.status === 200)
            {
                try
                {
                    var Data = JSON.parse(xhttp.responseText);
                    var A = document.getElementById("quickLoginA");

                    if (!A)
                    {
                        A = document.createElement("A");
                        A.setAttribute("id", "quickLoginA");
                        Div.appendChild(A);
                    }

                    A.setAttribute("href", Data.signUrl);

                    if (Data.text)
                    {
                        var Pre = document.getElementById("quickLoginPre");

                        if (!Pre)
                        {
                            Pre = document.createElement("PRE");
                            Pre.setAttribute("id", "quickLoginPre");
                            A.appendChild(Pre);
                        }

                        Pre.innerText = Data.text;

                        var Img = document.getElementById("quickLoginImg");
                        if (Img)
                            Img.parentNode.removeChild(Img);
                    }
                    else
                    {
                        var Img = document.getElementById("quickLoginImg");

                        if (!Img)
                        {
                            Img = document.createElement("IMG");
                            Img.setAttribute("id", "quickLoginImg");
                            A.appendChild(Img);
                        }

                        if (Data.base64)
                            Img.setAttribute("src", "data:" + Data.contentType + ";base64," + Data.base64);
                        else if (Data.src)
                        {
                            // The server doesn't always know what name and port the browser uses to reach it.
                            var Src = new URL(Data.src, Uri);
                            Img.setAttribute("src", new URL(Src.pathname + Src.search, Uri).href + "&fg=Theme&bg=Theme");
                        }

                        Img.classList.add("sm-center");

                        var Pre = document.getElementById("quickLoginPre");
                        if (Pre)
                            Pre.parentNode.removeChild(Pre);
                    }

                    LoginTimer = window.setTimeout(function () { DisplayQuickLogin(); }, 2000);
                }
                catch (e)
                {
                    console.log(e);
                    console.log(xhttp.responseText);
                }
            }
            else
                ShowError(xhttp);
        };
    }

    var Uri = window.location.protocol + "//" + FindNeuronDomain() + "/QuickLogin";

    xhttp.open("POST", Uri, true);
    xhttp.setRequestHeader("Content-Type", "application/json");
    xhttp.send(JSON.stringify(
        {
            "serviceId": ServiceId,
            "tab": TabID,
            "mode": Mode,
            "purpose": Purpose
        }));
}

function SignatureReceivedBE(Empty)
{
    window.clearTimeout(LoginTimer);

    var From = new URLSearchParams(window.location.search).get("from");

    if (From && new URL(From, window.location.href).hostname === window.location.hostname)
        window.location.href = From;
    else
        window.location.href = "/Community/Index.md";
}

var LoginTimer = null;

// The page must be in place. The load event also waits for images, which takes long on slow connections.
document.addEventListener("DOMContentLoaded", DisplayQuickLogin);

setTimeout(() => {
    location.href = "/"
}, 5 * 60 * 1000)