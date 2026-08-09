fx_version 'cerulean'
game 'gta5'

shared_script '@ox_lib/init.lua'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client.lua',
    'client_extensions.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
    'server_extensions.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/pscripts.css',
    'html/script.js',
    'html/pscripts.js',
    'html/assets/*',
}

author      'FlipperZeus'
description 'Police MDT'
version     '1.1'