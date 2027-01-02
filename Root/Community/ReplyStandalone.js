// The page of a reply also shows the post, and the replies above the reply. This script opens it at the reply.
// It is a file of its own, since browsers can use an old Community.js for many hours after an update.

document.addEventListener("DOMContentLoaded", function ()
{
	var Section = document.querySelector("section.linkedReply");
	if (!Section || window.location.hash)
		return;

	var Navigation = performance.getEntriesByType("navigation")[0];
	var Type = Navigation ? Navigation.type : "";

	if (Type === "back_forward")
		return;		// The browser returns to the position the reader had.

	var Moved = false;

	function ShowReply()
	{
		// The browser also returns to that position when the page is reloaded. At the top of the page, there is none to return to.

		if (Moved || (Type === "reload" && window.scrollY > 0))
			return;

		var Header = document.getElementById("native-header");
		var Top = window.scrollY + Section.parentNode.getBoundingClientRect().top;

		window.scrollTo({ "top": Top - (Header ? Header.offsetHeight : 0) - 16, "behavior": "instant" });
	}

	function ReaderMoves(Event)
	{
		// A key used to open or reload the page can still be held down.

		if (Event.type !== "keydown" || /^(Arrow|Page|Home|End|Tab| )/.test(Event.key))
			Moved = true;
	}

	for (var Name of ["wheel", "touchstart", "mousedown", "keydown"])
		window.addEventListener(Name, ReaderMoves, { "passive": true });

	if (Type !== "reload")
		ShowReply();

	window.addEventListener("load", function ()
	{
		// Pictures above the reply have been loaded. Browsers return to an earlier position directly after this event.

		window.setTimeout(ShowReply, 0);
	});
});