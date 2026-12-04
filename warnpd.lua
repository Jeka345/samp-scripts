script_authors("Evgeniy Zolotov")
script_version("1.0")
require ('moonloader')
local sampev = require 'lib.samp.events'
local effil = require('effil')
local encoding = require('encoding') -- подключаем библиотеку encoding для перевода текста из Windows-1251 в UTF-8
local u8 = encoding.UTF8
encoding.default = 'CP1251'

local settings = {
    token = '7378643986:AAEoB3aitf_JW0W89KqUgkd4xFxKMpOlpsc',
    chat_id = -1002175005257,
	vk_id = 8,
	vk_id_ob = 9,
	token_vk = "vk1.a.dVIWXVvLc_UDvV2jrDdeqle_53Z5y76byQTa8KszkSpRwTerDobOXpsukmfkyvt2chFWpu4__QpsnHKcWRjjfbbnh2m7w8GuvP0I9XfP7jdPRYL5hBbhDrlRkSHgY2fwvPEF7nZqxltz4UxQh168QTRT5JZ_ghPty5kamvjMvvP8ZvAE9xSIxHwyX8n3ZVx8LPWnUD7P49ofWLVhFMzuZg"
}
local message = ''
local parse = false

function sendTelegramMessage(text)
    local url = ('https://api.telegram.org/bot' .. settings.token .. '/sendMessage?chat_id=' .. settings.chat_id .. '&text=' .. url_encode(u8(text):gsub('{......}', '')))
    asyncHttpRequest('POST', url, nil, function(resolve)
    end, function(err)
        msg('Ошибка при отправке сообщения в Telegram!')
    end)
end

function sendVK(text)
	lua_thread.create(function()
		local url = ('https://api.vk.com/method/messages.send?message=' .. url_encode(u8(text):gsub('{......}', '')) .. '&chat_id=' .. settings.vk_id .. '&access_token=' .. settings.token_vk .. '&random_id=0&v=5.199')
		asyncHttpRequest('POST', url, nil, function(resolve)
		end, function(err)
			msg('Ошибка при отправке сообщения в VK!')
		end)
		wait(1400)
		local url = ('https://api.vk.com/method/messages.send?message=' .. url_encode(u8(text):gsub('{......}', '')) .. '&chat_id=' .. settings.vk_id_ob .. '&access_token=' .. settings.token_vk .. '&random_id=0&v=5.199')
		asyncHttpRequest('POST', url, nil, function(resolve)
		end, function(err)
			msg('Ошибка при отправке сообщения в VK!')
		end)
	end)
end

function main()
	repeat wait(0) until isSampAvailable()
	wait(2000)
	sampAddChatMessage(string.format("{7CFC00}[PWARNPD]: {66CDAA}Скрипт был успешно загружен. Автор: {B0C4DE}%s.", table.concat(thisScript().authors, ", ")), 0x20B2AA)
	sampAddChatMessage("{7CFC00}[PWARNPD]: {66CDAA}Если у вас отсутствует доступ к скрипту, свяжитесь в вк {E0FFFF}http://vk.com/liveevg", 0x20B2AA)
	sampAddChatMessage("{7CFC00}[PWARNPD]: {4169E1}Специально для проекта: {E0FFFF}Samp-Rp.Ru!", 0x4169E1)
	sampRegisterChatCommand("pwarn", pwarntime)
	sampRegisterChatCommand("punwarn", punwarntime)
	sampRegisterChatCommand("pgiverank", disgiverank)
	sampRegisterChatCommand("puninvite", duninvite)
	sampRegisterChatCommand("pinvite", dinvite)
	wait(3000)
	res()
end

function getTableUsersByUrl(url)
    local n_file, bool, users = os.getenv('TEMP')..os.time(), false, {}
    downloadUrlToFile(url, n_file, function(id, status)
        if status == 6 then bool = true end
    end)
    while not doesFileExist(n_file) do wait(0) end
    if bool then
        local file = io.open(n_file, 'r')
        for w in file:lines() do
            local n, d = w:match('(.+)')
            users[#users+1] = { name = n }
        end
        file:close()
        os.remove(n_file)
    end
    return bool, users
end

function isAvailableUser(users, name)
    for i, k in pairs(users) do
        if k.name == name then
            return true
        end
    end
    return false
end

function res()
	local bool, users = getTableUsersByUrl('https://jeka345.github.io/nicks-script-pd')
	local _, myid = sampGetPlayerIdByCharHandle(playerPed)
	if not isAvailableUser(users, sampGetPlayerNickname(myid)) then
		print('У вас нет доступа к скрипту')
		thisScript():unload()
	else
		print("Script loaded, have fun")
	end
end

function dinvite(arg)
	if arg:find('(.+) (.+)(%s+)(.+)') then
		arg1, arg2, arg3, arg4 = arg:match('(.+) (.+)(%s+)(.+)')
		local MyHandle = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
		local MyName_Give = sampGetPlayerNickname(MyHandle)
		if sampIsPlayerConnected(arg1) then
			local MyName_Out = sampGetPlayerNickname(arg1)
			local DateInvite = os.date("%d.%m.%Y")
			local timer = os.time()
			local DateGiveRank_Next = "После сдачи экзамена"
			local RangReason
			RangReason = string.format("%s %s", arg2, arg4)
			SendWebhook('https://discord.com/api/webhooks/'..string.reverse('2f_aztB6vVgxOeypR6NREDrANTfW60j5TO6BsiIUu7CHVO3NfdklqxWpjDwEb_Husknx/6926374834515566521')..'', ([[{
				"content": "Отслеживание принятий",
				"embeds": [
				  {
					"title": "",
					"description": "**Принял:** `%s`\n**Принят:** `%s`\n**Дата принятия:** `%s`\n**Причина:** `%s`\n**Следующий срок повышения:** `%s`",
					"color": 16711757
				  }
				],
				"attachments": []
			  }]]):format(MyName_Give, MyName_Out, DateInvite, RangReason, DateGiveRank_Next))
				lua_thread.create(function()
					sampAddChatMessage(string.format(">> %s принят в организацию, информация отправлена в дискорд/вк/телеграм <<", MyName_Out), 0x2E8B57)
					wait(1400)
					sampSendChat("/invite "..arg1.."")
					wait(1400)
					sendTelegramMessage(string.format("Для поиска по нику\n#%s\nСотрудник %s принят\nПринял: %s\nДата принятия: %s\nПричина: %s", MyName_Out, MyName_Out, MyName_Give, DateInvite, RangReason))
				end)
				sendVK(string.format("Для поиска по нику\n#%s\nСотрудник %s принят\nПринял: %s\nДата принятия: %s\nПричина: %s", MyName_Out, MyName_Out, MyName_Give, DateInvite, RangReason))
		else
			sampAddChatMessage("[Pinvite]: {90EE90}Принять игрока невозможно", 0x01A0E9)
		end
	else
		sampAddChatMessage("[Pinvite]: {90EE90}Используйте {B0C4DE}/pinvite id reason для принятия во фракцию", 0x01A0E9)
	end
end

function disgiverank(arg)
	if arg:find('(.+) (%d+) (%d+) (.+)(%s+)(.+)') then
		arg1, arg2, arg3, arg4, arg5, arg6 = arg:match('(.+) (%d+) (%d+) (.+)(%s+)(.+)')
		local MyHandle = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
		local MyName_Give = sampGetPlayerNickname(MyHandle)
		if sampIsPlayerConnected(arg1) then
			local MyName_Out = sampGetPlayerNickname(arg1)
			local OldRang = tonumber(arg2)
			local RangGive = tonumber(arg3)
			local nextday
			local RangReason
			local Rangset
			local Randmem
			local RandKs
			local timer = os.time()
			local DateUninvite = os.date("%d.%m.%Y")
			if RangGive >= 2 and RangGive <= 3 then
				nextday = timer+2*24*60*60
			elseif RangGive >= 4 and RangGive <= 6 then
				nextday = timer+3*24*60*60
			elseif RangGive >= 7 and RangGive <= 9 then
				nextday = timer+5*24*60*60
			elseif RangGive >= 10 and RangGive <= 13 then
				nextday = timer+7*24*60*60
			end
			if OldRang <= RangGive then
				Rangset = "повышен"
				Randmem = "повысил"
				RandKs = "повышения"
			else
				Rangset = "понижен"
				Randmem = "понизил"
				RandKs = "понижения"
			end
			RangReason = string.format("%s %s", arg4, arg6)
			local DateGiveRank = os.date("%d.%m.%Y")
			local DateGiveRank_Next = os.date("%d.%m.%Y", nextday)
			SendWebhook('https://discord.com/api/webhooks/'..string.reverse('2f_aztB6vVgxOeypR6NREDrANTfW60j5TO6BsiIUu7CHVO3NfdklqxWpjDwEb_Husknx/6926374834515566521')..'', ([[{
				"content": "Отслеживание повышения",
				"embeds": [
				  {
					"title": "",
					"description": "**Дата %s:** `%s`\n**%s сотрудник:** `%s`\n**%s сотрудник:**  `%s`\n**%s на: `%d` ранг**\n**Причина:** `%s`\n**Следующее повышение:** `%s`",
					"color": 16711757
				  }
				],
				"attachments": []
			  }]]):format(RandKs, DateGiveRank, Randmem, MyName_Give, Rangset, MyName_Out, Rangset, RangGive, RangReason, DateGiveRank_Next))
				lua_thread.create(function()
					sampAddChatMessage(string.format(">> %s %s на %d ранг, информация отправлена в дискорд/вк/телеграм <<", MyName_Out, Rangset, RangGive), 0x2E8B57)
					wait(1400)
					rpnick = string.gsub(MyName_Out, "_", " ")
					sampSendChat(string.format("/r Сотрудник %s %s по службе, поздравим его!", rpnick, Rangset))
					wait(1400)
					sampSendChat("/giverank "..arg1.." "..arg3.." "..arg4.."")
					wait(1400)
					sendTelegramMessage(string.format("Для поиска по нику\n#%s\nСотрудник %s %s по службе\n%d >> %d ранг\n%s %s\nДата %s %s\nПричина %s\nСледующее повышение %s", MyName_Out, MyName_Out, Rangset, OldRang, RangGive, Randmem, MyName_Give, RandKs, DateUninvite, RangReason, DateGiveRank_Next))
				end)
				sendVK(string.format("Для поиска по нику\n#%s\nСотрудник %s %s по службе\n%d >> %d ранг\n%s %s\nДата %s %s\nПричина %s\nСледующее повышение %s", MyName_Out, MyName_Out, Rangset, OldRang, RangGive, Randmem, MyName_Give, RandKs, DateUninvite, RangReason, DateGiveRank_Next))
		else
			sampAddChatMessage("[PGiveRank]: {90EE90}Повысить игрока невозможно", 0x01A0E9)
		end
	elseif arg:find('(.+) (%d+) (%d+) (.+)') then
		arg1, arg2, arg3, arg4 = arg:match('(.+) (%d+) (%d+) (.+)')
		local MyHandle = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
		local MyName_Give = sampGetPlayerNickname(MyHandle)
		if sampIsPlayerConnected(arg1) then
			local MyName_Out = sampGetPlayerNickname(arg1)
			local OldRang = tonumber(arg2)
			local RangGive = tonumber(arg3)
			local RangReason
			local DateGiveRank_Next
			local DateUninvite = os.date("%d.%m.%Y")
			local timer = os.time()
			if RangGive >= 2 and RangGive <= 3 then
				nextday = timer+2*24*60*60
			elseif RangGive >= 4 and RangGive <= 6 then
				nextday = timer+3*24*60*60
			elseif RangGive >= 7 and RangGive <= 9 then
				nextday = timer+5*24*60*60
			elseif RangGive >= 10 and RangGive <= 12 then
				nextday = timer+7*24*60*60
			end
			if OldRang <= RangGive then
				Rangset = "повышен"
				Randmem = "повысил"
				RandKs = "повышения"
			else
				Rangset = "понижен"
				Randmem = "понизил"
				RandKs = "понижения"
			end
			DateGiveRank_Next = os.date("%d.%m.%Y", nextday)
			RangReason = string.format("%s", arg4)
			local DateGiveRank = os.date("%d.%m.%Y")
			SendWebhook('https://discord.com/api/webhooks/'..string.reverse('2f_aztB6vVgxOeypR6NREDrANTfW60j5TO6BsiIUu7CHVO3NfdklqxWpjDwEb_Husknx/6926374834515566521')..'', ([[{
				"content": "Отслеживание повышения",
				"embeds": [
				  {
					"title": "",
					"description": "**Дата %s:** `%s`\n**%s сотрудник:** `%s`\n**%s сотрудник:**  `%s`\n**%s на: `%d` ранг**\n**Причина:** `%s`\n**Следующее повышение:** `%s`",
					"color": 16711757
				  }
				],
				"attachments": []
			  }]]):format(RandKs, DateGiveRank, Randmem, MyName_Give, Rangset, MyName_Out, Rangset, RangGive, RangReason, DateGiveRank_Next))
				lua_thread.create(function()
					sampAddChatMessage(string.format(">> %s %s %d >> %d ранг, информация отправлена в дискорд/вк/телеграм <<", MyName_Out, Rangset, OldRang, RangGive), 0x2E8B57)
					wait(1400)
					rpnick = string.gsub(MyName_Out, "_", " ")
					sampSendChat(string.format("/r Сотрудник %s %s по службе, поздравим его!", rpnick, Rangset))
					wait(1400)
					sampSendChat("/giverank "..arg1.." "..arg3.." "..arg4.."")
					wait(1400)
					sendTelegramMessage(string.format("Для поиска по нику\n#%s\nСотрудник %s %s по службе\n%d >> %d ранг\n%s %s\nДата %s %s\nПричина %s\nСледующее повышение %s", MyName_Out, MyName_Out, Rangset, OldRang, RangGive, Randmem, MyName_Give, RandKs, DateUninvite, RangReason, DateGiveRank_Next))
				end)
				sendVK(string.format("Для поиска по нику\n#%s\nСотрудник %s %s по службе\n%d >> %d ранг\n%s %s\nДата %s %s\nПричина %s\nСледующее повышение %s", MyName_Out, MyName_Out, Rangset, OldRang, RangGive, Randmem, MyName_Give, RandKs, DateUninvite, RangReason, DateGiveRank_Next))
		else
			sampAddChatMessage("[PGiveRank]: {90EE90}Повысить игрока невозможно", 0x01A0E9)
		end
	else
		sampAddChatMessage("[PGiveRank]: {90EE90}Используйте {B0C4DE}/pgiverank id oldrang giverang reason для повышения", 0x01A0E9)
	end
end

function duninvite(arg)
	if arg:find('(.+) (.+)(%s+)(.+)') then
		arg1, arg2, arg3, arg4 = arg:match('(.+) (.+)(%s+)(.+)')
		local MyHandle = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
		local MyName_Give = sampGetPlayerNickname(MyHandle)
		if sampIsPlayerConnected(arg1) then
			local MyName_Out = sampGetPlayerNickname(arg1)
			local RangReason = string.format("%s %s", arg2, arg4)
			local DateUninvite = os.date("%d.%m.%Y")
			SendWebhook('https://discord.com/api/webhooks/'..string.reverse('2f_aztB6vVgxOeypR6NREDrANTfW60j5TO6BsiIUu7CHVO3NfdklqxWpjDwEb_Husknx/6926374834515566521')..'', ([[{
				"content": "Отслеживание увольнений",
				"embeds": [
				  {
					"title": "",
					"description": "**Уволил сотрудник:** `%s`\n**Уволен сотрудник:**  `%s`\n**Дата увольнения сотрудника:** `%s`\n**Причина увольнения:** `%s`",
					"color": 16711757
				  }
				],
				"attachments": []
			  }]]):format(MyName_Give, MyName_Out, DateUninvite, RangReason))
				lua_thread.create(function()
					sampAddChatMessage(string.format(">> %s уволен, информация отправлена в дискорд/вк/телеграм <<", MyName_Out), 0x2E8B57)
					wait(1400)
					rpnick = string.gsub(MyName_Out, "_", " ")
					sampSendChat(string.format("/r Сотрудник %s покинул ряды ПД, причина %s!", rpnick, RangReason))
					wait(1400)
					sampSendChat("/uninvite "..arg1.." "..arg2.." "..arg4.."")
					wait(1400)
					sendTelegramMessage(string.format("Для поиска по нику\n#%s\nСотрудник %s уволен\nУволил %s\nПричина %s\nДата увольнения %s", MyName_Out, MyName_Out, MyName_Give, RangReason, DateUninvite))
				end)
				sendVK(string.format("Для поиска по нику\n#%s\nСотрудник %s уволен\nУволил %s\nПричина %s\nДата увольнения %s", MyName_Out, MyName_Out, MyName_Give, RangReason, DateUninvite))
		else
			sampAddChatMessage("[PUninvite]: {90EE90}Уволить игрока невозможно", 0x01A0E9)
		end
	elseif arg:find('(.+) (.+)') then
		arg1, arg2 = arg:match('(.+) (.+)')
		local MyHandle = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
		local MyName_Give = sampGetPlayerNickname(MyHandle)
		if sampIsPlayerConnected(arg1) then
			local MyName_Out = sampGetPlayerNickname(arg1)
			local RangReason = string.format("%s", arg2)
			local DateUninvite = os.date("%d.%m.%Y")
			SendWebhook('https://discord.com/api/webhooks/'..string.reverse('2f_aztB6vVgxOeypR6NREDrANTfW60j5TO6BsiIUu7CHVO3NfdklqxWpjDwEb_Husknx/6926374834515566521')..'', ([[{
				"content": "Отслеживание увольнений",
				"embeds": [
				  {
					"title": "",
					"description": "**Уволил сотрудник:** `%s`\n**Уволен сотрудник:**  `%s`\n**Дата увольнения сотрудника:** `%s`\n**Причина увольнения:** `%s`",
					"color": 16711757
				  }
				],
				"attachments": []
			  }]]):format(MyName_Give, MyName_Out, DateUninvite, RangReason))
				lua_thread.create(function()
					sampAddChatMessage(string.format(">> %s уволен, информация отправлена в дискорд/вк/телеграм <<", MyName_Out), 0x2E8B57)
					wait(1400)
					rpnick = string.gsub(MyName_Out, "_", " ")
					sampSendChat(string.format("/r Сотрудник %s покинул ряды ПД, причина %s!", rpnick, RangReason))
					wait(1400)
					sampSendChat("/uninvite "..arg1.." "..arg2.." "..arg4.."")
					wait(1400)
					sendTelegramMessage(string.format("Для поиска по нику\n#%s\nСотрудник %s уволен\nУволил %s\nПричина %s\nДата увольнения %s", MyName_Out, MyName_Out, MyName_Give, RangReason, DateUninvite))
				end)
				sendVK(string.format("Для поиска по нику\n#%s\nСотрудник %s уволен\nУволил %s\nПричина %s\nДата увольнения %s", MyName_Out, MyName_Out, MyName_Give, RangReason, DateUninvite))
		else
			sampAddChatMessage("[PUninvite]: {90EE90}Уволить игрока которого нет в сети невозможно", 0x01A0E9)
		end
	else
		sampAddChatMessage("[PUninvite]: {90EE90}Используйте {B0C4DE}/puninvite id reason для увольнения", 0x01A0E9)
	end
end

function pwarntime(arg)
	if arg:find('(.+) (.+)(%s+)(.+)') then
		arg1, arg2, arg3, arg4 = arg:match('(.+) (.+)(%s+)(.+)')
		local MyHandle = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
		local MyName_Give = sampGetPlayerNickname(MyHandle)
		if sampIsPlayerConnected(arg1) then
			local MyName_Out = sampGetPlayerNickname(arg1)
			local RangReason = string.format("%s %s", arg2, arg4)
			local DateUninvite = os.date("%d.%m.%Y")
			local DateGiveRank_Next
			local timer = os.time()
			nextday = timer+5*24*60*60
			DateGiveRank_Next = os.date("%d.%m.%Y", nextday)
			SendWebhook('https://discord.com/api/webhooks/'..string.reverse('2f_aztB6vVgxOeypR6NREDrANTfW60j5TO6BsiIUu7CHVO3NfdklqxWpjDwEb_Husknx/6926374834515566521')..'', ([[{
				"content": "Система выговоров ЛСПД",
				"embeds": [
				  {
					"title": "",
					"description": "**Выдал сотрудник:** `%s`\n**Выговор выдан:**  `%s`\n**Дата выговора:** `%s`\n**Причина:** `%s`\n**Выговор активен до:** `%s`",
					"color": 16711757
				  }
				],
				"attachments": []
			  }]]):format(MyName_Give, MyName_Out, DateUninvite, RangReason, DateGiveRank_Next))
				lua_thread.create(function()
					sampAddChatMessage(string.format(">> выговор %s выдан, информация отправлена в дискорд/telegram/вконтакте <<", MyName_Out), 0x2E8B57)
					wait(1400)
					rpnick = string.gsub(MyName_Out, "_", " ")
					sampSendChat(string.format("/r Сотрудник %s получил выговор по причине %s", rpnick, RangReason))
					wait(1400)
					sampSendChat("/fb вся информация по выговору доступна в дискорд канале LSPD..")
					wait(1400)
					sampSendChat("/fb текстовые каналы >> выговоры составу")
					wait(1400)
					sampSendChat("/fb либо в ТГ канале Выговоры составу LSPD, ссылка на форуме")
					wait(1400)
					sampSendChat("/fb так же выговор можно посмотреть в конфе LSPD в вконтакте")
					wait(1400)
					sendTelegramMessage(string.format("Сотрудник: %s получил выговор\nВыдал: %s\nДата выговора: %s\nПричина: %s\nВыговор активен до: %s", MyName_Out, MyName_Give, DateUninvite, RangReason, DateGiveRank_Next))
				end)
				sendVK(string.format("Сотрудник: %s получил выговор\nВыдал: %s\nДата выговора: %s\nПричина: %s\nВыговор активен до: %s", MyName_Out, MyName_Give, DateUninvite, RangReason, DateGiveRank_Next))
		else
			sampAddChatMessage("[PWARNPD]: {90EE90}Выдать выговор данному игроку нельзя", 0x01A0E9)
		end
	elseif arg:find('(.+) (.+)') then
		arg1, arg2 = arg:match('(.+) (.+)')
		local MyHandle = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
		local MyName_Give = sampGetPlayerNickname(MyHandle)
		if sampIsPlayerConnected(arg1) then
			local MyName_Out = sampGetPlayerNickname(arg1)
			local RangReason = string.format("%s", arg2)
			local DateUninvite = os.date("%d.%m.%Y")
			local DateGiveRank_Next
			local timer = os.time()
			nextday = timer+5*24*60*60
			DateGiveRank_Next = os.date("%d.%m.%Y", nextday)
			SendWebhook('https://discord.com/api/webhooks/'..string.reverse('2f_aztB6vVgxOeypR6NREDrANTfW60j5TO6BsiIUu7CHVO3NfdklqxWpjDwEb_Husknx/6926374834515566521')..'', ([[{
				"content": "Система выговоров ЛСПД",
				"embeds": [
				  {
					"title": "",
					"description": "**Выдал сотрудник:** `%s`\n**Выговор выдан:**  `%s`\n**Дата выговора:** `%s`\n**Причина:** `%s`\n**Выговор активен до:** `%s`",
					"color": 16711757
				  }
				],
				"attachments": []
			  }]]):format(MyName_Give, MyName_Out, DateUninvite, RangReason, DateGiveRank_Next))
				lua_thread.create(function()
					sampAddChatMessage(string.format(">> выговор %s выдан, информация отправлена в дискорд/telegram/вконтакте <<", MyName_Out), 0x2E8B57)
					wait(1400)
					rpnick = string.gsub(MyName_Out, "_", " ")
					sampSendChat(string.format("/r Сотрудник %s получил выговор по причине %s", rpnick, RangReason))
					wait(1400)
					sampSendChat("/fb вся информация по выговору доступна в дискорд канале LSPD..")
					wait(1400)
					sampSendChat("/fb текстовые каналы >> выговоры составу")
					wait(1400)
					sampSendChat("/fb либо в ТГ канале Выговоры составу LSPD, ссылка на форуме")
					wait(1400)
					sampSendChat("/fb так же выговор можно посмотреть в конфе LSPD в вконтакте")
					wait(1400)
					sendTelegramMessage(string.format("Сотрудник: %s получил выговор\nВыдал: %s\nДата выговора: %s\nПричина: %s\nВыговор активен до: %s", MyName_Out, MyName_Give, DateUninvite, RangReason, DateGiveRank_Next))
				end)
				sendVK(string.format("Сотрудник: %s получил выговор\nВыдал: %s\nДата выговора: %s\nПричина: %s\nВыговор активен до: %s", MyName_Out, MyName_Give, DateUninvite, RangReason, DateGiveRank_Next))
		else
			sampAddChatMessage("[PWARNPD]: {90EE90}Выдать выговор данному игроку нельзя", 0x01A0E9)
		end
	else
		sampAddChatMessage("[PWARNPD]: {90EE90}Используйте {B0C4DE}/pwarn id reason для выдачи выговора", 0x01A0E9)
	end
end

function punwarntime(arg)
	if arg:find('(.+) (.+)(%s+)(.+)') then
		arg1, arg2, arg3, arg4 = arg:match('(.+) (.+)(%s+)(.+)')
		local MyHandle = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
		local MyName_Give = sampGetPlayerNickname(MyHandle)
		if sampIsPlayerConnected(arg1) then
			local MyName_Out = sampGetPlayerNickname(arg1)
			local RangReason = string.format("%s %s", arg2, arg4)
			local DateUninvite = os.date("%d.%m.%Y")
			SendWebhook('https://discord.com/api/webhooks/'..string.reverse('2f_aztB6vVgxOeypR6NREDrANTfW60j5TO6BsiIUu7CHVO3NfdklqxWpjDwEb_Husknx/6926374834515566521')..'', ([[{
				"content": "Система выговоров ЛСПД",
				"embeds": [
				  {
					"title": "",
					"description": "**Аннулировал сотрудник:** `%s`\n**Выговор аннулирован сотруднику:**  `%s`\n**Причина:** `%s`",
					"color": 16711757
				  }
				],
				"attachments": []
			  }]]):format(MyName_Give, MyName_Out, RangReason))
				lua_thread.create(function()
					sampAddChatMessage(string.format(">> выговор %s аннулирован, информация отправлена в дискорд/telegram/вконтакте <<", MyName_Out), 0x2E8B57)
					wait(1400)
					rpnick = string.gsub(MyName_Out, "_", " ")
					sampSendChat(string.format("/r Выговор %s аннулирован, причина %s", rpnick, RangReason))
					wait(1400)
					sendTelegramMessage(string.format("Выговор: %s аннулирован\nАннулировал: %s\nПричина: %s", MyName_Out, MyName_Give, RangReason))
				end)
				sendVK(string.format("Выговор: %s аннулирован\nАннулировал: %s\nПричина: %s", MyName_Out, MyName_Give, RangReason))
		else
			sampAddChatMessage("[PWARNPD]: {90EE90}Снять выговор данному игроку нельзя", 0x01A0E9)
		end
	elseif arg:find('(.+) (.+)') then
		arg1, arg2 = arg:match('(.+) (.+)')
		local MyHandle = select(2, sampGetPlayerIdByCharHandle(PLAYER_PED))
		local MyName_Give = sampGetPlayerNickname(MyHandle)
		if sampIsPlayerConnected(arg1) then
			local MyName_Out = sampGetPlayerNickname(arg1)
			local RangReason = string.format("%s", arg2)
			local DateUninvite = os.date("%d.%m.%Y")
			SendWebhook('https://discord.com/api/webhooks/'..string.reverse('2f_aztB6vVgxOeypR6NREDrANTfW60j5TO6BsiIUu7CHVO3NfdklqxWpjDwEb_Husknx/6926374834515566521')..'', ([[{
				"content": "Система выговоров ЛСПД",
				"embeds": [
				  {
					"title": "",
					"description": "**Аннулировал сотрудник:** `%s`\n**Выговор аннулирован сотруднику:**  `%s`\n**Причина:** `%s`",
					"color": 16711757
				  }
				],
				"attachments": []
			  }]]):format(MyName_Give, MyName_Out, RangReason))
				lua_thread.create(function()
					sampAddChatMessage(string.format(">> выговор %s аннулирован, информация отправлена в дискорд/telegram/вконтакте	<<", MyName_Out), 0x2E8B57)
					wait(1400)
					rpnick = string.gsub(MyName_Out, "_", " ")
					sampSendChat(string.format("/r Выговор сотруднику %s аннулирован, причина %s", rpnick, RangReason))
					wait(1400)
					sendTelegramMessage(string.format("Выговор: %s аннулирован\nАннулировал: %s\nПричина: %s", MyName_Out, MyName_Give, RangReason))
				end)
				sendVK(string.format("Выговор: %s аннулирован\nАннулировал: %s\nПричина: %s", MyName_Out, MyName_Give, RangReason))
		else
			sampAddChatMessage("[PWARNPD]: {90EE90}Снять выговор данному игроку нельзя", 0x01A0E9)
		end
	else
		sampAddChatMessage("[PWARNPD]: {90EE90}Используйте {B0C4DE}/punwarn id reason для снятие выговора", 0x01A0E9)
	end
end

local ansi_decode = {
    [128]='\208\130',[129]='\208\131',[130]='\226\128\154',[131]='\209\147',[132]='\226\128\158',[133]='\226\128\166',
    [134]='\226\128\160',[135]='\226\128\161',[136]='\226\130\172',[137]='\226\128\176',[138]='\208\137',[139]='\226\128\185',
    [140]='\208\138',[141]='\208\140',[142]='\208\139',[143]='\208\143',[144]='\209\146',[145]='\226\128\152',
    [146]='\226\128\153',[147]='\226\128\156',[148]='\226\128\157',[149]='\226\128\162',[150]='\226\128\147',[151]='\226\128\148',
    [152]='\194\152',[153]='\226\132\162',[154]='\209\153',[155]='\226\128\186',[156]='\209\154',[157]='\209\156',
    [158]='\209\155',[159]='\209\159',[160]='\194\160',[161]='\209\142',[162]='\209\158',[163]='\208\136',
    [164]='\194\164',[165]='\210\144',[166]='\194\166',[167]='\194\167',[168]='\208\129',[169]='\194\169',
    [170]='\208\132',[171]='\194\171',[172]='\194\172',[173]='\194\173',[174]='\194\174',[175]='\208\135',
    [176]='\194\176',[177]='\194\177',[178]='\208\134',[179]='\209\150',[180]='\210\145',[181]='\194\181',
    [182]='\194\182',[183]='\194\183',[184]='\209\145',[185]='\226\132\150',[186]='\209\148',[187]='\194\187',
    [188]='\209\152',[189]='\208\133',[190]='\209\149',[191]='\209\151'
}

function AnsiToUtf8(s)
    local r, b = ''
    for i = 1, s and s:len() or 0 do
        b = s:byte(i)
        if b < 128 then
            r = r..string.char(b)
        else
            if b > 239 then
                r = r..'\209'..string.char(b - 112)
            elseif b > 191 then
                r = r..'\208'..string.char(b - 48)
            elseif ansi_decode[b] then
                r = r..ansi_decode[b]
            else
                r = r..'_'
            end
        end
    end
    return r
end

function url_encode(text)
    local text = string.gsub(text, "([^%w-_ %.~=])", function(c)
        return string.format("%%%02X", string.byte(c))
    end)
    local text = string.gsub(text, " ", "+")
    return text
end

function asyncHttpRequest(method, url, args, resolve, reject)
    local request_thread = effil.thread(function (method, url, args)
       local requests = require 'requests'
       local result, response = pcall(requests.request, method, url, args)
       if result then
          response.json, response.xml = nil, nil
          return true, response
       else
          return false, response
       end
    end)(method, url, args)
    -- Если запрос без функций обработки ответа и ошибок.
    if not resolve then resolve = function() end end
    if not reject then reject = function() end end
    -- Проверка выполнения потока
    lua_thread.create(function()
       local runner = request_thread
		while true do
          local status, err = runner:status()
          if not err then
			 if status == 'completed' then
				local result, response = runner:get()
				if result then
				   resolve(response)
				else
				   reject(response)
				end
				return
             elseif status == 'canceled' then
                return reject(status)
             end
			else
             return reject(err)
          end
          wait(0)
		end
    end)
end

function SendWebhook(URL, DATA, callback_ok, callback_error) -- Функция отправки запроса
    local function asyncHttpRequest(method, url, args, resolve, reject)
        local request_thread = effil.thread(function (method, url, args)
           local requests = require 'requests'
           local result, response = pcall(requests.request, method, url, args)
           if result then
              response.json, response.xml = nil, nil
              return true, response
           else
              return false, response
           end
        end)(method, url, args)
        if not resolve then resolve = function() end end
        if not reject then reject = function() end end
        lua_thread.create(function()
            local runner = request_thread
            while true do
                local status, err = runner:status()
                if not err then
                    if status == 'completed' then
                        local result, response = runner:get()
                        if result then
                           resolve(response)
                        else
                           reject(response)
                        end
                        return
                    elseif status == 'canceled' then
                        return reject(status)
                    end
                else
                    return reject(err)
                end
                wait(0)
            end
        end)
    end
    asyncHttpRequest('POST', URL, {headers = {['content-type'] = 'application/json'}, data = u8(DATA)}, callback_ok, callback_error)
end