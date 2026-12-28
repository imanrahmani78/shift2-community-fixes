@{
    # 'file inside the pack' = scale, edge sharpness (1.0 = soft, 1.8 = crisp icons)
    #   or 'buttons', scale   or 'text', edge steepness   or 'widths', width of the font picture
    Textures = @{
        menus = @{ 'MenuTextures.bff' = @{
            'gui\eac000.dds' = 4, 1.8;            'gui\consolebuttons000.dds' = 'buttons', 4
            'gui\font_block_gothic_16_distance.dds' = 'text', 1.5; 'gui\font_block_gothic_39_distance.dds' = 'text', 1.5
            'gui\regionflags000.dds' = 4, 1.5;    'gui\loadingsprites000.dds' = 4, 1.8
            'gui\upgradeicons000.dds' = 2, 1.4;   'gui\series_logos000.dds' = 2, 1.6
            'gui\carrenders000.dds' = 2, 1.4;     'gui\carrenders001.dds' = 2, 1.4
        } }
        hud = @{ 'IGPHASEHUD.bff' = @{
            'gui\eac000.dds' = 4, 1.8;            'gui\hudsprites000.dds' = 4, 1.8
            'gui\font_block_gothic_16_distance.dds' = 'text', 1.5;     'gui\font_block_gothic_39_distance.dds' = 'text', 1.5
            'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024; 'gui\font_block_gothic_39_distance.bfont' = 'widths', 1024
            'gui\hudspritesstart000.dds' = 4, 1.8
            'gui\hud\hud_generic_gauges.dds' = 4, 1.8
            'gui\hud\nissan_gt-r\hud_nissan_gt-r_gauges.dds' = 4, 1.8
            'gui\hud\vw_scirocco\hud_vw_scirocco_gauges.dds' = 4, 1.8
            'gui\hudtelemetrysprite_circle_256.dds' = 4, 1.8
            'gui\hudtelemetrysprite_g_meter.dds' = 4, 1.8
            'gui\hudtelemetrysprites000.dds' = 4, 1.8
        } }
        # New Xbox buttons and sharper text in the remaining packs. MenuTextures, IGPHASEHUD and GUILOADINGTEXTURES hold copies too, see above and below.
        prompts = @{
            'BOOTFLOW.bff' = @{ 'gui\consolebuttons000.dds' = 'bootbuttons', 2; 'gui\font_block_gothic_16_distance.dds' = 'text', 1.5; 'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024 }
            'MenuSetup.bff' = @{ 'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024; 'gui\font_block_gothic_39_distance.bfont' = 'widths', 1024 }
            'IGPHASEACTIVATE.bff' = @{ 'gui\consolebuttons000.dds' = 'buttons', 2
                'gui\font_block_gothic_16_distance.dds' = 'text', 1.5;      'gui\font_block_gothic_39_distance.dds' = 'text', 1.5
                'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024; 'gui\font_block_gothic_39_distance.bfont' = 'widths', 1024 }
        }
        # '*' means every picture in the pack.
        # Do not add GUICAREERPOSTERS: enlarged 2x it freezes the game while loading (it stops after about 16 MB).
        menuart = @{
            'GUITRACKLOGOS.bff' = @{ '*' = 3, 1.6 };         'GUITRACKMAPS_SMALL.bff' = @{ '*' = 3, 1.6 }
            'GUIMANUFACTURERLOGO_BIG.bff' = @{ '*' = 2, 1.6 }; 'GUIMANUFACTURERLOGOS.bff' = @{ '*' = 3, 1.6 }
            'GUITRACKIMAGESSELECTING.bff' = @{ '*' = 2, 1.3 }; 'GUIBADGES.bff' = @{ '*' = 3, 1.4 }
            'GUIGAMEMODEBANNERS.bff' = @{ '*' = 2, 1.3 };    'GUICARRENDERS.bff' = @{ '*' = 2, 1.4 }
            'GUIREWARDCARS.bff' = @{ '*' = 2, 1.4 };         'GUIWHEELRIMS.bff' = @{ '*' = 2, 1.4 }
            'GUIINSIGNIA.bff' = @{ '*' = 4, 1.8 };           'GUIRIVALINSIGNIA.bff' = @{ '*' = 4, 1.6 }
            'GUIREGIONALFLAGS.bff' = @{ '*' = 4, 1.5 };      'GUIVIDEOTHUMBNAILS.bff' = @{ '*' = 2, 1.3 }
            'GUILOADINGTEXTURES.bff' = @{ 'gui\consolebuttons000.dds' = 'buttons', 4; 'gui\loadingsprites000.dds' = 4, 1.8 }
        }
        effects = @{ 'IGPHASEFX.bff' = @{
            'effects\particles\textures\tyresmokeanim.dds' = 2, 1.1
            'effects\particles\textures\tyresmoke.dds' = 2, 1.1
            'effects\particles\textures\tyredust.dds' = 2, 1.1
            'effects\particles\textures\skidtarmac.dds' = 4, 1.2
            'effects\particles\textures\sparks.dds' = 4, 1.4
        } }
    }
    # Small pictures that the game also ships in a larger version. 
    # Score: use it only if the small one is found inside it. Whole: same artwork, use all of it. Otherwise the '*' scale applies.
    Larger = @{
        'GUITRACKIMAGESSELECTING.bff' = @{ From = 'GUITRACKIMAGESLOADING.bff'; Width = 620; Height = 700; Score = 0.97 }
        'GUIMANUFACTURERLOGOS.bff' = @{ From = 'GUIMANUFACTURERLOGO_BIG.bff'; Width = 256; Height = 256; Whole = $true }
    }
    # File lists in TOCFiles that must be updated with a part's packs
    Index = @{ hud = 'DirPaks.toc'; menuart = 'GuiPaks.toc' }
    # Xbox Series buttons: 'column,row' in the button sheet = icon in assets\xbox | colour | size within the cell
    Buttons = @{
        '0,0' = 'A|6CC24A|0.8';                '1,0' = 'B|F0483E|0.8';                '7,1' = 'X|3D9BF0|0.8';                '8,1' = 'Y|FFC22E|0.8'
        '2,0' = 'View|FFFFFF|0.8';             '6,1' = 'Menu|FFFFFF|0.8';             '3,0' = 'Left Bumper|FFFFFF|0.8';      '0,1' = 'Right Bumper|FFFFFF|0.8'
        '9,0' = 'Left Trigger|FFFFFF|0.8';     '5,1' = 'Right Trigger|FFFFFF|0.8';    '5,0' = 'Left Stick|FFFFFF|0.85';      '2,1' = 'Right Stick|FFFFFF|0.85'
        '6,0' = 'Left Stick Click|FFFFFF|0.85'; '4,1' = 'Right Stick Click|FFFFFF|0.85'
        '7,0' = 'Left Stick Left-Right|FFFFFF|0.92'; '8,0' = 'Left Stick Up-Down|FFFFFF|0.92'; '3,1' = 'Right Stick Up-Down|FFFFFF|0.92'
    }
    # The boot screens' sheet also has Xbox buttons in the keyboard slots
    BootButtons = @{
        '8,2' = 'A|6CC24A|0.8';           '5,2' = 'B|F0483E|0.8';            '1,4' = 'X|3D9BF0|0.8';             '3,4' = 'Y|FFC22E|0.8'
        '0,2' = 'View|FFFFFF|0.8';        '2,4' = 'Menu|FFFFFF|0.8';         '0,3' = 'Left Bumper|FFFFFF|0.8';   '8,3' = 'Right Bumper|FFFFFF|0.8'
        '2,3' = 'Left Trigger|FFFFFF|0.8'; '0,4' = 'Right Trigger|FFFFFF|0.8'; '6,3' = 'Right Stick|FFFFFF|0.85'
        '9,2' = 'Left Stick Click|FFFFFF|0.85'; '7,3' = 'Right Stick Click|FFFFFF|0.85'
    }
    # Tyre smoke. The cockpit version is left alone so smoke never blocks the view.
    Smoke = @{
        Pack = 'IGPHASEFX.bff'
        Files = 'tyresmokeai.psx', 'tyresmokedrift.psx', 'tyresmokedriftlocal.psx', 'tyresmokeplayer.psx', 'tyresmokeracelocal.psx', 'tyresmokewheelarch.psx'
        MaxParticles = 1.5; EmitRate = 1.4; Life = 1.3; Opacity = 1.25
    }
    # Gamepad "Custom" preset
    Controller = @{ DampeningEnabled = '0'; SpeedSensitiveSteering = '0.600000'; TurnDeadzone = '0.100000'; TurnSensitivity = '0.450000'; ThrottleDeadzone = '0.050000'; BrakeDeadzone = '0.050000' }
}
