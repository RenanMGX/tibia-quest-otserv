-- this is the first file executed when the application starts
-- we have to load the first modules form here

APP_NAME = "otserver"
APP_VERSION = 10414
APP_VERSION_STR = "1.4.14"
GAME_VERSION_STR = "15.32"

-- updater
Services = {
    --updater = "http://localhost/updater_api.php",
    --status = "http://localhost/login.php",
    --websites = "http://localhost/?subtopic=accountmanagement",
}

Servers_init = {
    ["127.0.0.1"] = {
        ["port"] = 7171,
        ["protocol"] = 1100,
        ["httpLogin"] = false
    }
}

g_app.setName("OTServer");
g_app.setCompactName("otclient");
g_app.setOrganizationName("otcr");

g_app.hasUpdater = function()
    if g_app.getOs() == "wasm" or g_resources.fileExists('/web_config.json') then
        return false
    end
    return (Services.updater and Services.updater ~= "" and g_modules.getModule("updater"))
end

-- setup logger
g_logger.setLogFile(g_resources.getWorkDir() .. g_app.getCompactName() .. '.log')
g_logger.info(os.date('== application started at %b %d %Y %X'))
g_logger.info("== operating system: " .. g_platform.getOSName())

-- print first terminal message
g_logger.info(g_app.getName() .. ' ' .. g_app.getVersion() .. ' rev ' .. g_app.getBuildRevision() .. ' (' ..
    g_app.getBuildCommit() .. ') built on ' .. g_app.getBuildDate() .. ' for arch ' ..
    g_app.getBuildArch())

-- setup lua debugger
if os.getenv("LOCAL_LUA_DEBUGGER_VSCODE") == "1" then
    require("lldebugger").start()
    g_logger.debug("Started LUA debugger.")
else
    g_logger.debug("LUA debugger not started (not launched with VSCode local-lua).")
end

-- add data directory to the search path
if not g_resources.addSearchPath(g_resources.getWorkDir() .. 'data', true) then
    g_logger.fatal('Unable to add data directory to the search path.')
end

-- add modules directory to the search path
if not g_resources.addSearchPath(g_resources.getWorkDir() .. 'modules', true) then
    g_logger.fatal('Unable to add modules directory to the search path.')
end

-- try to add mods path too
g_resources.addSearchPath(g_resources.getWorkDir() .. 'mods', true)

-- setup directory for saving configurations
g_resources.setupUserWriteDir(('%s/'):format(g_app.getCompactName()))

-- search all packages
g_resources.searchAndAddPackages('/', '.otpkg', true)

-- load settings
g_configs.loadSettings('/config.otml')

g_modules.discoverModules()

-- libraries modules 0-99
g_modules.autoLoadModules(99)
g_modules.ensureModuleLoaded('corelib')

if g_resources.fileExists('/web_config.json') then
    local okCfg, cfg = pcall(json.decode, g_resources.readFileContents('/web_config.json'))
    if okCfg and type(cfg) == 'table' then
        if type(cfg.serverName) == 'string' and #cfg.serverName > 0 then
            g_app.setName(cfg.serverName)
        end
        if cfg.clientAppVersionCode then
            APP_VERSION = tonumber(cfg.clientAppVersionCode) or APP_VERSION
        end
        if cfg.clientAppVersion then
            APP_VERSION_STR = tostring(cfg.clientAppVersion)
        end
        if cfg.gameVersion then
            GAME_VERSION_STR = tostring(cfg.gameVersion)
        end
        if type(cfg.host) == 'string' and #cfg.host > 0 then
            Servers_init = {
                [cfg.host] = {
                    ["port"] = tonumber(cfg.loginPort) or 7171,
                    ["protocol"] = tonumber(cfg.clientVersion) or 1100,
                    ["httpLogin"] = false
                }
            }
        end
    end
end

g_modules.ensureModuleLoaded('gamelib')
g_modules.ensureModuleLoaded('modulelib')
g_modules.ensureModuleLoaded("startup")

g_modules.autoLoadModules(999)
g_modules.ensureModuleLoaded('game_shaders') -- pre load

local function loadModules()
    -- client modules 100-499
    g_modules.autoLoadModules(499)
    g_modules.ensureModuleLoaded('client')

    -- game modules 500-999
    g_modules.autoLoadModules(999)
    g_modules.ensureModuleLoaded('game_interface')

    -- mods 1000-9999
    g_modules.autoLoadModules(9999)
    g_modules.ensureModuleLoaded('client_mods')

    local script = '/' .. g_app.getCompactName() .. 'rc.lua'

    if g_resources.fileExists(script) then
        dofile(script)
    end
end

-- run updater, must use data.zip
if g_app.hasUpdater() then
    g_modules.ensureModuleLoaded("updater")
    return Updater.init(loadModules)
end

loadModules()
