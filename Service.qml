import QtQuick

QtObject {
    id: service
    required property var host

    property bool loading: false
    property string errorMsg: ""
    property string gameId: ""
    property string gameName: ""
    property int unlockedCount: 0
    property int totalCount: 0
    property var achievements: []

    property var _lastSchemaGameId: ""
    property var _schemaMap: ({})

    function _get(url, onOk, onErr) {
        const xhr = new XMLHttpRequest()
        xhr.open("GET", url)
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status >= 200 && xhr.status < 300) {
                try {
                    onOk(JSON.parse(xhr.responseText))
                } catch (e) {
                    if (onErr) onErr("JSON inválido")
                }
            } else {
                if (onErr) onErr("HTTP " + xhr.status)
            }
        }
        xhr.send()
    }

    function refresh() {
        const apiKey = (host.secrets && host.secrets.apiKey) ? host.secrets.apiKey.trim() : ""
        const steamId = (host.settings && host.settings.steamId) ? host.settings.steamId.trim() : ""

        if (!apiKey) {
            errorMsg = "Falta la API Key de Steam (secrets)"
            gameId = ""
            return
        }
        if (!steamId) {
            errorMsg = "Configura tu SteamID64 en Ajustes"
            gameId = ""
            return
        }

        loading = true
        errorMsg = ""

        const summaryUrl = "https://api.steampowered.com/ISteamUser/GetPlayerSummaries/v2/?key="
            + encodeURIComponent(apiKey)
            + "&steamids=" + encodeURIComponent(steamId)

        _get(summaryUrl, function(data) {
            const players = data && data.response && data.response.players ? data.response.players : []
            if (players.length === 0) {
                loading = false
                errorMsg = "Perfil no encontrado"
                return
            }

            const p = players[0]
            if (!p.gameid) {
                loading = false
                gameId = ""
                gameName = ""
                unlockedCount = 0
                totalCount = 0
                achievements = []
                return
            }

            gameId = String(p.gameid)
            gameName = p.gameextrainfo || ("AppID " + gameId)

            if (_lastSchemaGameId !== gameId) {
                _fetchSchema(apiKey, steamId, gameId)
            } else {
                _fetchAchievements(apiKey, steamId, gameId)
            }
        }, function(err) {
            loading = false
            errorMsg = "Error conectando con Steam (" + err + ")"
        })
    }

    function _fetchSchema(apiKey, steamId, appId) {
        const lang = host.settings.language || "spanish"
        const url = "https://api.steampowered.com/ISteamUserStats/GetSchemaForGame/v2/?key="
            + encodeURIComponent(apiKey)
            + "&appid=" + encodeURIComponent(appId)
            + "&l=" + encodeURIComponent(lang)

        _get(url, function(data) {
            const list = data && data.game && data.game.availableGameStats && data.game.availableGameStats.achievements
                ? data.game.availableGameStats.achievements : []
            const map = {}
            for (let i = 0; i < list.length; i++) {
                map[list[i].name] = list[i]
            }
            _schemaMap = map
            _lastSchemaGameId = appId
            _fetchAchievements(apiKey, steamId, appId)
        }, function() {
            _lastSchemaGameId = ""
            _schemaMap = ({})
            _fetchAchievements(apiKey, steamId, appId)
        })
    }

    function _fetchAchievements(apiKey, steamId, appId) {
        const lang = host.settings.language || "spanish"
        const url = "https://api.steampowered.com/ISteamUserStats/GetPlayerAchievements/v1/?key="
            + encodeURIComponent(apiKey)
            + "&appid=" + encodeURIComponent(appId)
            + "&steamid=" + encodeURIComponent(steamId)
            + "&l=" + encodeURIComponent(lang)

        _get(url, function(data) {
            loading = false
            const stats = data && data.playerstats ? data.playerstats : null
            if (!stats || !stats.success || !stats.achievements) {
                errorMsg = "Este juego no tiene logros o el perfil es privado"
                unlockedCount = 0
                totalCount = 0
                achievements = []
                return
            }

            const raw = stats.achievements
            let unlocked = 0
            const merged = []

            for (let i = 0; i < raw.length; i++) {
                const a = raw[i]
                const meta = _schemaMap[a.apiname] || {}
                const isDone = a.achieved === 1
                if (isDone) unlocked++
                merged.push({
                    apiName: a.apiname,
                    name: a.name || meta.displayName || a.apiname,
                    description: a.description || meta.description || "",
                    achieved: isDone,
                    unlockTime: a.unlocktime || 0,
                    icon: isDone ? (meta.icon || "") : (meta.icongray || meta.icon || "")
                })
            }

            // Primero los desbloqueados más recientes, luego los pendientes
            merged.sort(function(x, y) {
                if (x.achieved !== y.achieved) return x.achieved ? -1 : 1
                return y.unlockTime - x.unlockTime
            })

            unlockedCount = unlocked
            totalCount = raw.length
            achievements = merged
        }, function(err) {
            loading = false
            errorMsg = "No se pudieron cargar los logros (" + err + ")"
        })
    }

    property Timer timer: Timer {
        running: service.host.working
        repeat: true
        triggeredOnStart: true
        interval: Math.max(15, service.host.settings.refreshSeconds || 30) * 1000
        onTriggered: service.refresh()
    }
}