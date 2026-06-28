fx_version 'cerulean'
game 'gta5'
author '22scripts, xLaugh'
version '0.0.2'

lua54 'yes'

escrow_ignore {
    'config.lua',
    'bridge/client.lua',
    'bridge/server.lua',
    'client/client.lua',
    'server/server.lua',
}

shared_scripts {
    'config.lua'
}

client_scripts {
    'bridge/client.lua',
    'client/client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'bridge/server.lua',
    'server/server.lua'
}

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/style.css',
    'ui/script.js',
    'ui/faggio.webp',
    'ui/kalahari.webp'
}
