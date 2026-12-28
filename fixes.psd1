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
        # Each car's own dials are in Dir\GUI.bff. 'hudsize' draws the digital displays and race panels at 3x their size.
        hud = @{ 'Dir\GUI.bff' = @{
            'gui\hud\*_gauges.dds' = 2, 1.8;      'gui\display_*.dds' = 2, 1.8;     'gui\font_display_*.dds' = 4, 1.8;   'gui\font_hud_display01_medium.dds' = 4, 1.8
            'gui\hud_generic_01.dds' = 2, 1.8;    'gui\hud_nissan_r35_gt1.dds' = 2, 1.8; 'gui\hud_radical_sr3.dds' = 2, 1.8
            'gui\hud\_*\hud_defaults.xml' = 'hudsize', 3 }
        'IGPHASEHUD.bff' = @{
            'gui\hud_*_gauges.dds' = 4, 1.8;      'gui\font_display_*.dds' = 4, 1.8
            'gui\hud\hud_common.xml' = 'hudsize', 3; 'gui\hud\hud_defaults.xml' = 'hudsize', 3; 'gui\hud\_*\hud_defaults.xml' = 'hudsize', 3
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
            'BOOTFLOW.bff' = @{ 'cameras\cameraconfig.xml' = 'settings', 0; 'gui\consolebuttons000.dds' = 'bootbuttons', 2; 'gui\font_block_gothic_16_distance.dds' = 'text', 1.5; 'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024 }
            'MenuSetup.bff' = @{ 'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024; 'gui\font_block_gothic_39_distance.bfont' = 'widths', 1024 }
        }
        # Less blur, better reflections and mirrors. This pack also holds the in-race buttons and text.
        view = @{ 'IGPHASEACTIVATE.bff' = @{
                'cameras\cameraconfig.xml' = 'settings', 0; 'cameras\speeddepthoffield.xml' = 'settings', 0; 'cameras\collisionblur.xml' = 'settings', 0; 'render\viewsettings.xml' = 'settings', 0
                'gui\consolebuttons000.dds' = 'buttons', 2
                'gui\font_block_gothic_16_distance.dds' = 'text', 1.5;      'gui\font_block_gothic_39_distance.dds' = 'text', 1.5
                'gui\font_block_gothic_16_distance.bfont' = 'widths', 1024; 'gui\font_block_gothic_39_distance.bfont' = 'widths', 1024 }
        }
        # Detailed car models stay visible further away
        cars = @{ 'Vehicles\vehiclespersistent.bff' = @{ 'vehicles\cars.lod' = 'cardetail', 0 } }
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
        '0,0' = 'A|6CC24A|0.64';                '1,0' = 'B|F0483E|0.64';                '7,1' = 'X|3D9BF0|0.64';                '8,1' = 'Y|FFC22E|0.64'
        '2,0' = 'View|FFFFFF|0.64';             '6,1' = 'Menu|FFFFFF|0.64';             '3,0' = 'Left Bumper|FFFFFF|0.64';      '0,1' = 'Right Bumper|FFFFFF|0.64'
        '9,0' = 'Left Trigger|FFFFFF|0.64';     '5,1' = 'Right Trigger|FFFFFF|0.64';    '5,0' = 'Left Stick|FFFFFF|0.68';      '2,1' = 'Right Stick|FFFFFF|0.68'
        '6,0' = 'Left Stick Click|FFFFFF|0.68'; '4,1' = 'Right Stick Click|FFFFFF|0.68'
        '7,0' = 'Left Stick Left-Right|FFFFFF|0.736'; '8,0' = 'Left Stick Up-Down|FFFFFF|0.736'; '3,1' = 'Right Stick Up-Down|FFFFFF|0.736'
    }
    # The boot screens' sheet also has Xbox buttons in the keyboard slots
    BootButtons = @{
        '8,2' = 'A|6CC24A|0.64';           '5,2' = 'B|F0483E|0.64';            '1,4' = 'X|3D9BF0|0.64';             '3,4' = 'Y|FFC22E|0.64'
        '0,2' = 'View|FFFFFF|0.64';        '2,4' = 'Menu|FFFFFF|0.64';         '0,3' = 'Left Bumper|FFFFFF|0.64';   '8,3' = 'Right Bumper|FFFFFF|0.64'
        '2,3' = 'Left Trigger|FFFFFF|0.64'; '0,4' = 'Right Trigger|FFFFFF|0.64'; '6,3' = 'Right Stick|FFFFFF|0.68'
        '9,2' = 'Left Stick Click|FFFFFF|0.68'; '7,3' = 'Right Stick Click|FFFFFF|0.68'
    }
    # Single values: '[<view name> > ]element@attribute' = new value. Original value in the comment.
    # '<name> : property' is for files that list <prop name=... data=...> under a named block.
    Settings = @{
        # Head movement in the helmet view. The normal cockpit view uses 0;0;1.5
        'cameras\cameraconfig.xml' = @{ 'HelmetCam : HeadPhysicsScale' = '0.8;0.1;1' }   # 2;0.1;2.1 in races
        'cameras\speeddepthoffield.xml' = @{
            'MaxBlur@near_low' = '0.0'            # 0.75  blur near the car at speed
            'MaxBlur@near_high' = '0.0'           # 1.0
            'HelmetCam@MaxBlurNear' = '0.5'       # 2.0   helmet view, cockpit
            'HelmetCam@MaxBlurFar' = '0.25'       # 1.0   helmet view, beyond the corner
        }
        'cameras\collisionblur.xml' = @{ 'Blur@maxblur' = '1.0' }   # 4.0
        'render\viewsettings.xml' = @{
            'outsideEnvmap > range@value' = '400.0'          # 100   reflections on your car: distance in metres
            'outsideEnvmap > lod_scale@value' = '1.5'        # 3     lower = more detailed models
            'outsideEnvmap > lod_offset@value' = '5.0'       # 20
            'wetreflecttrack > lod_scale@value' = '1.0'      # 2     wet road
            'wetreflecttrack > lod_offset@value' = '5.0'     # 20
            'wetreflectcars > lod_scale@value' = '1.0'       # 2
            'wetreflectcars > lod_offset@value' = '5.0'      # 20
            'mirror > range@value' = '1000.0'                # 500
            'mirror > lod_scale@value' = '1.5'               # 4
            'mirror > lod_offset@value' = '5.0'              # 20
        }
    }
    # Distances in metres where cars switch to simpler models (A, B) and where parts disappear (C). Never lowers an original value.
    CarDetail = @{ LODA = 100; LODB = 200; LODC = 300 }      # original: about 10, 60 and 30-500
    CarDetailOther = @{ LODA = 30; LODB = 60; LODC = 100 }   # small parts, original: 3, 14, 25
    # Cars that still use the 'box influence' collision setting (FeelerFlags=1), which makes cars stick together on contact.
    # The other 81 cars already use 0. Found by the Unofficial Community Patch.
    Contact = 'AC_Cobra_427', 'Alpina_B6_GT3', 'Aston_Martin_DBR9', 'Aston_Martin_DBRS9', 'AUDI_R8', 'AUDI_R8_LMS', 'AUDI_RS4', 'Audi_S4', 'Bentley_Continental',
        'BMW_Z4_GT3', 'CAMARO', 'CAMARO_DP', 'CHEVROLET_C6Z06', 'Chevrolet_Corvette_1967', 'Chevrolet_Corvette_C6R_GT1', 'Chevrolet_Corvette_GT3',
        'Dodge_Challenger_RT_1971', 'DODGE_CHALLENGER_SRT8', 'DODGE_CHARGER_RT_69', 'dodge_vipersrt10', 'ford_gt', 'Ford_GT_GT1', 'Ford_GT_GT3',
        'Ford_Mustang_2010', 'Ford_Mustang_FALKEN', 'Ford_Mustang_RTRX', 'Lamborghini_Gallardo_GT3', 'Lexus_LFA', 'Maserati_MC12', 'Mazda_RX7_FC_Rival',
        'Mercedes_SL65', 'Mercedes_SLR722', 'MERCEDES_SLR_MOSS', 'Mercedes_SLS', 'Nissan_GT-R_GT1', 'Nissan_GTR', 'Nissan_GTR_Dday', 'Nissan_GTR_SPECV',
        'Nissan_GTR_SPECV_Rival', 'Scion_tC_TeamNFS', 'SHELBY_GT500_67', 'SHELBY_TERLINGUA'
    # Tyre smoke. The cockpit version is left alone so smoke never blocks the view.
    Smoke = @{
        Pack = 'IGPHASEFX.bff'
        Files = 'tyresmokeai.psx', 'tyresmokedrift.psx', 'tyresmokedriftlocal.psx', 'tyresmokeplayer.psx', 'tyresmokeracelocal.psx', 'tyresmokewheelarch.psx'
        MaxParticles = 1.5; EmitRate = 1.4; Life = 1.3; Opacity = 1.25
    }
    # Gamepad "Custom" preset
    Controller = @{ DampeningEnabled = '0'; SpeedSensitiveSteering = '0.600000'; TurnDeadzone = '0.100000'; TurnSensitivity = '0.450000'; ThrottleDeadzone = '0.050000'; BrakeDeadzone = '0.050000' }
}
