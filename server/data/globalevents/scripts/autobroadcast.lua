-- ELERA TIBIA 

function onThink(interval, lastExecution)
	local templeCooldownMinutes = tonumber(os.getenv("GAME_TEMPLE_COOLDOWN_MINUTES")) or 10
	templeCooldownMinutes = math.max(0, templeCooldownMinutes)

    local MESSAGE = {
        "[COMMANDS] !kills - !bless - !aol - !buyhouse - !sellhouse - !serverinfo - !online - !uptime - !exp - !outfit .",
		string.format("[COMANDOS] Use !temple para teleportar ao templo da sua cidade uma vez a cada %d minuto(s). Não use em combate ou com caveira vermelha/preta.", templeCooldownMinutes),
        "[TIBIA CLIENT UPDATED] http://elera-global.net/?subtopic=downloads Use our Own Client to avoid debugs and can use all the functions of the server.",
		"[SECURITY] Do not use the same passwords of others otservers, they can hack your account (use diferent accounts).",
		"[RULES] http://elera-global.net/?subtopic=tibiarules Read the rules to avoid punishments.",
		"[FACEBOOK] https://www.facebook.com/Elerabest/",
    }
    Game.broadcastMessage(MESSAGE[math.random(1, #MESSAGE)], MESSAGE_EVENT_ADVANCE) 
    return true
end