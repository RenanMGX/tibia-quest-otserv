-- Grand Master Oberon Verbal Debate handler (returns true = TALKACTION_CONTINUE so speech appears in local chat)
function onSay(player, words, param)
	local fullSpeech = words
	if param and param ~= "" then
		fullSpeech = words .. " " .. param
	end
	FalconBastion.tryDebateAnswer(player, fullSpeech)
	return true
end
